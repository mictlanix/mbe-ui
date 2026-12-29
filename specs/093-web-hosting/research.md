# Research: Web hosting on DigitalOcean App Platform (093)

**Date**: 2026-12-28. Sources: the live trial (`mbe-web-demo`), `doctl` 1.177
help, DigitalOcean docs, local image builds. **[verified]** means observed on
this account or machine; **[docs]** means documented but not yet exercised;
**[to verify]** is settled by the quickstart.

## R1. Image: stable nginx, one manifest, bundle as the build context

**Decision**: `tool/release/web/Dockerfile` on `nginx:1.30.9-alpine` pinned by
digest, plus `tool/release/web/nginx.conf`. Build with

```bash
docker build --platform linux/amd64 --provenance=false --sbom=false \
  -f tool/release/web/Dockerfile --build-context conf=tool/release/web \
  --label org.opencontainers.image.revision="$SHA" -t "$IMAGE" build/web
```

**Rationale**

- App Platform accepts only Linux/AMD64 images **[docs]**; the Mac is arm64.
- Default `docker build` adds an attestation. The trial's single release became
  **three** manifests in the registry: an index with the tag, the real image and
  the attestation, the last two untagged **[verified]**. Deleting the tagged one
  would leave the 43 MB image behind, and DigitalOcean's untagged clean-up could
  remove a part the live release needs. With attestations off, one release is one
  manifest **[verified: Q3]**.
- The bundle is the build context, so what ships is what was built (FR-002) and
  66 MB need not be copied. This form of build works locally **[verified]**.
- The trial used nginx 1.27.5, now outdated; 1.30.9 is the current stable.

**nginx rules**, all from the trial: `.mjs` as `application/javascript` (still
missing from the stock types in 1.30.9 **[verified]**), gzip including
`application/wasm`, `Cache-Control: no-cache` because Flutter's file names carry
no hash (FR-006), unknown paths to `index.html`. The app uses `#/` addresses, so
that last rule is only a safety net.

**Alternatives**: static site (git only, rejected in the spec); a different web
server (no gain over the setup already proven).

## R2. Release identity: the image tag

**Decision**: tag `<deployment>-<version>-<build>[-dirty]` in the one repository
`mbe-web`, matched per deployment with
`^<deployment>-[0-9]+\.[0-9]+\.[0-9]+-[0-9]+(-dirty)?$`.

**Rationale**: the free plan allows one repository **[verified]**, so the
deployment must be in the tag. Deployment names may contain `-` and digits;
requiring the full `x.y.z` keeps `demo` from matching `demo-2-1.0.0-5`. The build
number is unique per deployment (minutes since 2026-01-01), which makes it the
handle for restoring. Preflight refuses a tag that already exists. The commit is
in the git tag, as for iOS, and in the image label.

## R3. Hosting settings: `deploy/<deployment>.app.yaml`

**Decision**: a standard App Platform spec per hosted deployment, with
`tag: __TAG__` filled in by the script. The file's presence makes a deployment
hosted (FR-012). Preflight validates it offline
(`doctl apps spec validate --schema-only`) and enforces the name
`mbe-web-<deployment>`, repository `mbe-web` and no autodeploy.

**Rationale**: the name is what `doctl` matches to update an app, so a file copied
from `demo` without changing the name would overwrite the demo site; the name rule
prevents that. The native format means a domain or size change later needs no
script change.

**Alternatives**: keys in `<deployment>.release` and a generated spec: another
format to invent and extend.

## R4. Publish: upsert, then poll with our own limit

**Decision**: `doctl apps create --spec - --upsert --update-sources`, then poll
the app until the active deployment has our tag, up to 5 minutes. A deployment
phase of `ERROR` or `CANCELED` fails at once, looking only at deployments that did
not exist before this run: a restore reuses a tag, and an old failure with that tag
must not count. A rejected release's image is then deleted; after a timeout it is
kept, because it may still go live.

**Rationale**: one command covers the first and later releases. The help text says
an upsert without `--update-sources` does not pull changes from the registry, so
the flag is explicit. `--wait` has no limit we control, and the spec asks for one.
The trial went from create to active in 23 seconds **[verified]**.

New containers receive traffic only after their health check passes, and old ones
are drained **[docs]**, so a release that cannot start should leave the old one
serving (FR-004/005) **[verified: Q2, Q5]**. Two details seen in practice:

- For a few seconds during a changeover both versions answer.
- After a rejected release App Platform redeploys the previous one by itself, but
  the app's saved settings keep naming the rejected tag. The next release or restore
  corrects them.

## R5. Confirmation from the public address

**Decision**: poll `<address>/version.json` for the released `build_number` (up to
2 minutes), then check status and content type of `/`, `main.dart.mjs`,
`main.dart.wasm`, `main.dart.js` and `pdfjs/pdf.worker.min.mjs`.

**Rationale**: `version.json` is written by the Flutter build and is already
served **[verified]**, so nothing has to be added to the app. It also settles two
releases at once: whoever is not live reports failure.

## R6. Restoring: the live spec with another tag

**Decision**: `--restore <build>` takes the app's **live** spec, changes only the
image tag and applies it as in R4, then confirms as in R5.

**Rationale**: a rollback happens under pressure, often from a dirty tree or
another branch, and must not also push local hosting settings.

**Alternatives**: App Platform's own rollback: ten most recent deployments, not
tied to our build numbers, and it can leave the app in a rolled-back state to be
settled later.

## R7. Clean-up: delete manifests each time, reclaim storage rarely

**Decision**: after a confirmed release, delete the manifests of this deployment's
releases beyond the 3 newest, never the live one. Then, only if the registry uses
more than **400 MB**, start garbage collection without waiting for it. Never pass
`--include-untagged-manifests`. Preflight refuses to publish while a collection is
running.

**Rationale**

- Deleting a manifest does not free its layers; garbage collection does **[docs]**.
- Collection makes the registry read-only and first waits for earlier push
  credentials to expire, up to 15 minutes **[docs]**. Running it after every
  release would block the next one.
- Sizes measured: about 29 MB of shared nginx 1.30.9 layers plus 23 MB per
  release **[verified]**. A deleted manifest can stay listed for a short while. The 400 MB mark is reached after about 16 releases,
  leaving over 100 MB free, room for about five more.
- Push credentials are issued for 15 minutes, not without expiry, so they never
  extend that wait.

DigitalOcean also offers automatic collection without downtime, in public preview,
enabled in the console. RELEASING.md mentions it as optional; nothing depends on it.

**Risk**: the pricing page says the allowance is prorated in a month when the
registry was active for fewer than 28 days. The registry dates from 29 December, so
a push could be refused early on. If so, the release fails with that message and the
live site is unaffected.

## R8. Credentials

**Decision**: `DIGITALOCEAN_ACCESS_TOKEN` only. `doctl` reads it from the
environment. For the push, `doctl registry docker-config --read-write
--expiry-seconds 900` goes to a private temporary `DOCKER_CONFIG`, removed on exit;
`DOCKER_HOST` is captured first, because Docker Desktop's socket is found through
the normal config.

**Rationale**: `doctl registry login` would leave a credential in
`~/.docker/config.json` (FR-021). The temporary form worked in the trial
**[verified]**. Permissions: `account:read`; `app` create, read, update; `registry`
create, read, update, delete.

## R9. Tests

**Decision**: `tool/release/hosting_test.sh`, plain bash, no framework, for the
pure functions: matching tags to a deployment, choosing what to delete, finding a
build. ShellCheck for all scripts; everything else through the quickstart.

**Rationale**: choosing what to delete is the one step where a mistake destroys
something. Bash must stay 3.2 compatible (macOS).
