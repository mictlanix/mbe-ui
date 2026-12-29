# Implementation Plan: Web hosting on DigitalOcean App Platform

**Branch**: `093-web-hosting` | **Date**: 2026-12-28 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/093-web-hosting/spec.md`

## Summary

`tool/release.sh web <deployment>` goes from build-only to publishing. It packages
the bundle it just built in a small nginx image, pushes it to the team's registry,
points the deployment's App Platform app at it, and confirms from the public address
that the released build is being served. `--releases` and `--restore <build>` undo a
bad release without rebuilding. Old releases are deleted after each success. A
deployment is hosted only if `deploy/<deployment>.app.yaml` exists; only `demo` gets
one now.

## Technical Context

**Language/Version**: Bash 3.2 (macOS default), as in spec 045

**Primary Dependencies**: `doctl` 1.177, Docker 28 with buildx, `jq`, `curl`; image base `nginx:1.30.9-alpine`

**Storage**: DigitalOcean Container Registry `mictlanix`, repository `mbe-web`, free plan

**Testing**: ShellCheck; `tool/release/hosting_test.sh` for the pure functions; [quickstart.md](quickstart.md) against the demo site

**Target Platform**: scripts on macOS, CI-ready; App Platform, region `sfo`, Linux/AMD64

**Project Type**: release tooling (CLI); no `lib/` change

**Performance Goals**: publish in under 10 minutes, restore in under 5

**Constraints**: one repository and about 500 MB; no prompts; no credential left on disk; $5 a month per site

**Scale/Scope**: one hosted deployment now, about five on the free plan

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Verdict | Notes |
|---|---|---|
| I. Feature-first layered architecture | N/A | No `lib/` code. |
| II. Riverpod | N/A | — |
| III. Contract-driven API integration | PASS | No API change. Requests from the new address were accepted in the trial; any later restriction is an mbe-api issue. |
| IV. Deny-by-default RBAC | N/A | — |
| V. White-labeled design system | PASS | Brand and settings still resolve at build time; hosting adds one optional file per deployment and nothing per customer in code. |
| VI. Desktop/web-first | PASS | — |
| VII. Online-only, server-rendered documents | PASS | The app stays on one origin, with no third-party CDN. |
| Tech stack defaults | PASS | No new app dependency. |
| Quality gates | PASS | ShellCheck, a script test for deletion logic, `flutter test` unaffected. |

**Post-design re-check**: unchanged; no violations.

## Project Structure

### Documentation (this feature)

```text
specs/093-web-hosting/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/release-cli.md
└── tasks.md                  # /speckit-tasks
```

### Source Code (repository root)

```text
tool/
├── release.sh                # CHANGED: --releases, --restore, tag web releases, usage
└── release/
    ├── web.sh                # CHANGED: preflight and publish for hosted deployments
    ├── hosting.sh            # NEW: registry and App Platform functions
    ├── hosting_test.sh       # NEW: tests for the pure functions
    └── web/
        ├── Dockerfile        # NEW
        └── nginx.conf        # NEW
deploy/
├── demo.app.yaml             # NEW: hosting settings of the demo site
├── README.md                 # CHANGED: the new optional file
└── RELEASING.md              # CHANGED: publish, restore, setup, costs
```

**Structure Decision**: extend spec 045's layout. `web.sh` keeps the build;
everything that talks to DigitalOcean goes in `hosting.sh`, so the pure functions can
be tested by sourcing one file.

## Points to watch

- **Attestations must be off**, or clean-up either frees nothing or breaks the live
  release (research R1). The trial's release has them; the quickstart removes it once.
- **`--update-sources` is needed** when updating the app (R4).
- **`all` now publishes the web app** for hosted deployments, so it needs the token
  and Docker. Without them only the web part fails.
- **Interruption-free releases and failed starts** rest on documentation until
  quickstart Q2 and Q5 pass.

## Complexity Tracking

No violations.
