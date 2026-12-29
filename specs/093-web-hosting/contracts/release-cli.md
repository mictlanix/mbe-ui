# Contract: release CLI additions (093)

Extends [spec 045's contract](../../045-deploy-scripts/contracts/release-cli.md).
Anything not listed is unchanged.

## Commands

```text
tool/release.sh web <deployment>                    publish if hosted, otherwise build only
tool/release.sh web <deployment> --releases         list restorable releases
tool/release.sh web <deployment> --restore <build>  make an earlier release live
```

`--releases` and `--restore` are valid only for `web`, and not together or with
`--build-only`; otherwise usage error (`2`).

| Mode | Clean tree | Token, `doctl`, `jq` | Docker running |
|---|---|---|---|
| publish, hosted | required (or `--allow-dirty`) | required | required |
| publish, not hosted | required (or `--allow-dirty`) | – | – |
| `--build-only` | required (or `--allow-dirty`) | – | – |
| `--releases` | – | required | – |
| `--restore` | – | required | – |

`tool/release.sh all <deployment>` publishes a hosted web app too.

## Preflight additions (exit `3`, nothing built)

- `DIGITALOCEAN_ACCESS_TOKEN` not set, or rejected
- Docker, `doctl` or `jq` missing; Docker not running
- `deploy/<deployment>.app.yaml` invalid, or breaking a rule in the data model
- a registry clean-up is running (try again in up to 15 minutes)
- this release's tag already exists, with or without `-dirty`

## Publish sequence

build → package → push → deploy → confirm → delete old releases → git tag

A failure up to "confirm" exits `1` and names the step. If the new version is live
but fails confirmation, the message includes the `--restore` command for the
previous release. A failure while deleting old releases is a warning.

If the host rejects the new version, its image is deleted from the registry. If the
command only ran out of time, the image is kept, since it may still go live.

`<deployment>/web/v<version>-<build>` is created locally, and pushed with
`--push-tag`, as for iOS.

## Output

Last line on success:

```text
RELEASED deployment=demo platform=web version=1.0.0 build=521463 commit=8b0c6596 destination=https://…ondigitalocean.app
RESTORED deployment=demo platform=web version=1.0.0 build=521463 destination=https://…ondigitalocean.app
```

A deployment that is not hosted keeps `destination=build/web`, after a line saying
it was not published because `deploy/<deployment>.app.yaml` does not exist.

`--releases`, newest first:

```text
BUILD    VERSION  PUBLISHED             LIVE
521980   1.0.0    2026-12-29T12:10:04Z  *
521463   1.0.0    2026-12-29T03:28:56Z
```

`--restore` with an unknown build changes nothing, prints that list and exits `3`.
Restoring the live build reapplies its settings, confirms it and exits `0`; this also
repairs an app whose settings still name a rejected release.

## Environment

| Variable | Use |
|---|---|
| `DIGITALOCEAN_ACCESS_TOKEN` | the only credential; never printed |
