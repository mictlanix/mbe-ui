# Tasks: Web hosting on DigitalOcean App Platform

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/release-cli.md](contracts/release-cli.md), [quickstart.md](quickstart.md)

**Tests**: only `tool/release/hosting_test.sh` for the pure functions (research R9). Everything else is checked with ShellCheck and the quickstart.

## Rules for every task

- Bash 3.2 (macOS). No `mapfile`, no associative arrays. Under `set -u`, test an array's length before expanding it.
- Use `info`, `warn`, `die` (exit 1), `problem` (preflight, exit 3) from `tool/release/lib.sh`. Never prompt, never print the token.
- Do **not** use `make_tmp_dir`: called as `$(make_tmp_dir)` it registers the folder in a subshell, so it is never removed. Use `d="$(mktemp -d)"; TMP_DIRS+=("$d")` in the current shell.
- A change is done when `shellcheck tool/release.sh tool/release/*.sh` passes.
- Registry `mictlanix`, repository `mbe-web`, region `sfo`, app name `mbe-web-<deployment>`.

## Phase 1: Setup

- [x] T001 [P] Create `tool/release/web/Dockerfile`: `FROM nginx:1.30.9-alpine@sha256:<digest from "docker buildx imagetools inspect nginx:1.30.9-alpine">`, `COPY --from=conf nginx.conf /etc/nginx/conf.d/default.conf`, `COPY . /usr/share/nginx/html/`, `EXPOSE 8080`. The build context is `build/web`; `conf` is a named build context (research R1).
- [x] T002 [P] Create `tool/release/web/nginx.conf`: at http level `types { application/javascript mjs; }`; one `server` on `listen 8080` with `root /usr/share/nginx/html`; `gzip on`, `gzip_vary on`, `gzip_proxied any`, `gzip_types application/javascript application/wasm application/json text/css image/svg+xml font/ttf font/otf`; `add_header Cache-Control "no-cache" always`; `location / { try_files $uri $uri/ /index.html; }`. Comment why `.mjs` needs the extra type.
- [x] T003 [P] Create `deploy/demo.app.yaml` exactly as the data model says: `name: mbe-web-demo`, `region: sfo`, one service `web` with `image: {registry_type: DOCR, repository: mbe-web, tag: __TAG__}`, `http_port: 8080`, `instance_count: 1`, `instance_size_slug: apps-s-1vcpu-0.5gb`, `health_check: {http_path: /}`. Head it with a comment: the file's presence publishes this deployment and costs $5 a month.

## Phase 2: Foundational

**Blocks every user story.**

- [x] T004 Create `tool/release/hosting.sh` (sourced; defines functions and variables only) with constants `REGISTRY=mictlanix`, `REPOSITORY=mbe-web`, and: `app_spec_file` (echo `deploy/$DEPLOYMENT.app.yaml`), `is_hosted` (that file exists), `app_name` (`mbe-web-$DEPLOYMENT`).
- [x] T005 In `tool/release/hosting.sh` add pure functions. `release_tags DEPLOYMENT` reads tags on stdin, one per line, and prints only those matching `^DEPLOYMENT-[0-9]+\.[0-9]+\.[0-9]+-[0-9]+(-dirty)?$`, newest build first (numeric sort on the build field). `tag_build TAG` and `tag_version TAG` parse a matched tag, tolerating `-dirty` and `-` in the deployment name. `find_tag BUILD` reads tags on stdin and prints the one with that build, or returns 1.
- [x] T006 Create `tool/release/hosting_test.sh` (executable, plain bash, sources `tool/release/lib.sh` then `tool/release/hosting.sh`, exits non-zero on the first failed assertion). Cover T005: `demo` does not match `demo-2-1.0.0-5` or an empty tag; `demo-2` matches its own; `-dirty` tags parse; builds sort numerically (`999` before `1000` is older); `find_tag` misses return 1.
- [x] T007 In `tool/release/hosting.sh` add `preflight_hosting_account`: `require_tool doctl`, `require_tool jq`, `require_tool curl`, `require_env DIGITALOCEAN_ACCESS_TOKEN`; if all present, `doctl account get` must succeed, else `problem "DIGITALOCEAN_ACCESS_TOKEN was rejected by DigitalOcean"`. Add `app_json`: from `doctl apps list -o json`, the app whose `.spec.name` equals `app_name`, or empty.

**Checkpoint**: `tool/release/hosting_test.sh` passes.

## Phase 3: User Story 1 - Publish with one command (P1) — MVP

**Goal**: `tool/release.sh web demo` builds, publishes, confirms and prints the address.
**Independent test**: quickstart Q1, Q2, Q5.

- [x] T008 [US1] In `tool/release/hosting.sh` add `preflight_publish`: call `preflight_hosting_account`; `require_tool docker` and fail with `problem` unless `docker info` succeeds; `doctl apps spec validate --schema-only "$(app_spec_file)"`; check the file has `name: mbe-web-$DEPLOYMENT`, `repository: mbe-web`, `tag: __TAG__` and no `deploy_on_push`; `problem` if `doctl registry garbage-collection get-active` succeeds ("registry clean-up running; try again in up to 15 minutes"; its non-zero "not found" exit is the normal case); `problem` if `doctl registry repository list-tags mbe-web -o json` already holds the tag `$DEPLOYMENT-$(version_name)-$BUILD`, with or without `-dirty`. A missing repository (nothing pushed yet) is not an error.
- [x] T009 [US1] In `tool/release/hosting.sh` add `package_and_push TAG`: capture `DOCKER_HOST` from `docker context inspect --format '{{.Endpoints.docker.Host}}'` first; `docker build --platform linux/amd64 --provenance=false --sbom=false -f tool/release/web/Dockerfile --build-context conf=tool/release/web --label org.opencontainers.image.revision="$SHA" -t registry.digitalocean.com/mictlanix/mbe-web:TAG build/web`; make a private temp folder (see rules), write `doctl registry docker-config --read-write --expiry-seconds 900` to its `config.json`, and run only the push with `DOCKER_CONFIG` and `DOCKER_HOST` set; remove the folder right after, also on failure. `die` naming "package" or "push".
- [x] T010 [US1] In `tool/release/hosting.sh` add `deploy_tag TAG SPEC_TEXT_FILE`: note the app's existing deployment ids (none on a first release), replace the image tag, pipe to `doctl apps create --spec - --upsert --update-sources`; then poll `app_json` every 5 s for up to 300 s until `.active_deployment.spec.services[0].image.tag` equals TAG. Return 1 (rejected) if the apply is refused, or if a deployment with that tag whose id was **not** in the noted list (`doctl apps list-deployments <id> -o json`) is `ERROR` or `CANCELED`; return 2 on timeout. The caller names the step "deploy". Set `SITE_URL` to `.default_ingress`.
- [x] T011 [US1] In `tool/release/hosting.sh` add `confirm_live BUILD [PREVIOUS_BUILD]`: poll `$SITE_URL/version.json` up to 120 s until `.build_number` equals BUILD; then require HTTP 200 and the content type for `/` (`text/html`), `/main.dart.mjs` and `/pdfjs/pdf.worker.min.mjs` (`application/javascript`), `/main.dart.wasm` (`application/wasm`), `/main.dart.js` (`application/javascript`). `die` naming "confirm"; if PREVIOUS_BUILD is given, include `tool/release.sh web <deployment> --restore <PREVIOUS_BUILD>` in the message.
- [x] T012 [US1] In `tool/release/web.sh`: `preflight_web` calls `preflight_publish` only when `is_hosted` and `BUILD_ONLY` is 0. `publish_web`: if not hosted, `info "not published: deploy/$DEPLOYMENT.app.yaml does not exist"` and keep `DESTINATION="build/web"`; else remember the live tag, then `package_and_push`, `deploy_tag` with `deploy/$DEPLOYMENT.app.yaml` (on 1, delete the new image's manifest, warning if that fails, then `die`; on 2, `die` and keep the image), `confirm_live "$BUILD" <build of the previously live tag, if any>`, and set `DESTINATION="$SITE_URL"`. Tag is `$DEPLOYMENT-$VERSION-$BUILD`, plus `-dirty` when `$SHA` ends in `-dirty`. Replace the "Hosting is out of scope" header comment.
- [x] T013 [US1] In `tool/release.sh`: source `tool/release/hosting.sh` after `lib.sh`; after publishing, create the git tag `$DEPLOYMENT/web/v$VERSION-$BUILD` for hosted web releases as is done for iOS (same message and `--push-tag` handling), but never for a deployment that was not published.
- [x] T014 [US1] Commit the work so far (the release commands refuse a dirty tree), then run quickstart Q1 and `tool/release/hosting_test.sh`.
- [x] T015 [US1] Run quickstart Q2 on the demo site (needs a clean, committed tree; publishes for real), then Q3, including the one-time removal of the trial's three manifests — list them first and confirm none is the live one.
- [x] T016 [US1] Run quickstart Q5 (a release that cannot start) on a throwaway commit, then drop the commit.

**Checkpoint**: MVP — publishing works and a broken release does not replace the live one.

## Phase 4: User Story 2 - Go back to an earlier release (P2)

**Goal**: list and restore without rebuilding.
**Independent test**: quickstart Q4.

- [x] T017 [US2] In `tool/release/hosting.sh` add `list_releases`: join `doctl registry repository list-tags mbe-web -o json` with `release_tags`, print `BUILD VERSION PUBLISHED LIVE` newest first as in the contract, marking the live tag from `app_json`.
- [x] T018 [US2] In `tool/release/hosting.sh` add `restore_release BUILD`: find the tag with `find_tag`; if none, print `list_releases` and exit 3; else write the **live** spec (`doctl apps spec get <id>`) to a temp file, set only the image tag, and run `deploy_tag` then `confirm_live BUILD`, also when that build is already live. Never delete an image here. Remove the temp file on every path: this mode exits before `release.sh` installs its `cleanup` trap, so set a trap of its own. Print `RESTORED deployment=… platform=web version=… build=… destination=…`.
- [x] T019 [US2] In `tool/release.sh`: parse `--releases` and `--restore <build>` (a missing or non-numeric value is a usage error); they are valid only with `web`, exclude each other and `--build-only`. Handle them right after `load_deployment`, before the dirty-tree, API URL, overlay and build steps: require `is_hosted`, run `preflight_hosting_account`, `fail_if_problems`, run, exit. Add both to `usage`.
- [x] T020 [US2] Run quickstart Q4, including the check that `~/.docker/config.json` has no `registry.digitalocean.com` entry.

## Phase 5: User Story 3 - Stay within the free storage (P2)

**Goal**: old releases are removed automatically.
**Independent test**: quickstart Q6.

- [x] T021 [US3] In `tool/release/hosting.sh` add the pure function `releases_to_delete LIVE_TAG KEEP`: reads a deployment's tags on stdin (newest first, from `release_tags`) and prints those after the first KEEP, never LIVE_TAG.
- [x] T022 [US3] In `tool/release/hosting_test.sh` cover T021: fewer than KEEP prints nothing; a live release older than the newest 3 is not printed; another deployment's tags never appear when piped through `release_tags`.
- [x] T023 [US3] In `tool/release/hosting.sh` add `clean_up_releases`: for each tag from `releases_to_delete <live> 3`, find its digest with `doctl registry repository list-manifests mbe-web -o json`, `doctl registry repository delete-manifest mbe-web <digest> --force`, and name it with `info`. Skip a digest that another tag also points to. Then, only if `doctl registry get -o json` shows `storage_usage_bytes` above 400000000, `doctl registry garbage-collection start mictlanix --force` (never `--include-untagged-manifests`). Every failure is a `warn`, never `die`.
- [x] T024 [US3] In `tool/release/web.sh`, call `clean_up_releases` in `publish_web` after `confirm_live` succeeds, so a failure there never fails the release (check it under `set -e`).
- [x] T025 [US3] Run quickstart Q6.

## Phase 6: User Story 4 - Host another deployment (P3)

**Goal**: a new site needs only a settings file and the documented steps.
**Independent test**: quickstart Q7.

- [x] T026 [US4] In `deploy/RELEASING.md`: replace the "Web (build only…)" setup steps and the statements that web is not published (including the command block at the top) with: one-time setup (team access, token with `account:read`, `app` create/read/update, `registry` create/read/update/delete, kept in `pass`; `doctl`, `jq`, Docker running; registry `mictlanix`), publishing, `--releases`, `--restore`, what is kept and the 400 MB clean-up (optional console setting for automatic clean-up), hosting another deployment (copy `demo.app.yaml`, change `name`), taking a site down, and cost ($5 a month per site; free registry: one repository, about 500 MB). Keep the server-copy instructions only as the way to build without publishing.
- [x] T027 [P] [US4] In `deploy/README.md`, add the optional `deploy/<deployment>.app.yaml` file and that it starts a monthly charge.
- [x] T028 [US4] Run quickstart Q7. The free part (copied file with the wrong name is rejected) first; **ask the user before creating the second $5 site**, and delete it afterwards.

## Phase 7: Polish

- [x] T029 [P] Update `specs/045-deploy-scripts/spec.md` locked decision 2 and its "Out of Scope" web-hosting line with a one-line pointer: superseded by spec 093.
- [x] T030 Run `shellcheck`, `tool/release/hosting_test.sh` and quickstart Q1 once more; record the results, the publish and restore times (SC-001, SC-002) and the measured registry use per release in `specs/093-web-hosting/quickstart.md`.

## Dependencies

- Setup → Foundational → US1. US2 and US3 need US1. US4 needs US1 (its documentation also describes US2 and US3, so write T026 after them).
- T001, T002, T003 are parallel. So are T027 and T029. Most other tasks edit `hosting.sh` and run in order.

## Implementation strategy

1. **MVP**: Phases 1–3. Stop and check: publishing works.
2. Add US2 (undo), then US3 (clean-up). Publishing without US3 is safe for about 15 releases.
3. US4 and polish.
