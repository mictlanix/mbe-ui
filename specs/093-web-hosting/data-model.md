# Data model: Web hosting (093)

No database. State lives in the repository, the registry and App Platform.

## Hosting settings — `deploy/<deployment>.app.yaml`

App Platform spec. Optional; its presence makes the deployment hosted.

| Field | Rule |
|---|---|
| `name` | the app's name in DigitalOcean; unique among `deploy/*.app.yaml` |
| `domains` | optional: the site's own domain |
| `region` | `sfo` |
| `services` | exactly one, named `web` |
| `services[0].image.registry_type` | `DOCR` |
| `services[0].image.repository` | `mbe-web` |
| `services[0].image.tag` | the literal `__TAG__` |
| `services[0].image.deploy_on_push` | absent |
| `services[0].http_port` | `8080` |
| `services[0].instance_count`, `instance_size_slug` | `1`, `apps-s-1vcpu-0.5gb` ($5 a month) |
| `services[0].health_check.http_path` | `/` |

## Web release — one image in `registry.digitalocean.com/mictlanix/mbe-web`

| Attribute | Source |
|---|---|
| deployment, version, build, dirty | parsed from the tag (research R2) |
| digest, publication time | registry |
| commit | image label, and git tag `<deployment>/web/v<version>-<build>` |
| live | the app's active deployment uses this tag |

**States**: pushed → live → restorable → deleted. A restorable release can become
live again. Only a release that is not live can be deleted.

## Site — App Platform app

| Attribute | Use |
|---|---|
| id | found by name; never stored in the repository |
| address (`default_ingress`) | printed and used for confirmation; stable across releases |
| active deployment's image tag | which release is live |

`demo` is the trial's app, renamed from `mbe-web-demo` to `xbe-app-test` on 2026-12-29.
Its default address kept the old name; its own domain is `test.mbe.mictlanix.com`. The
same day it moved to the `cm` deployment, so that the site shows Casa Maestra's brand.

## Retention

Per deployment: the 3 highest build numbers, plus the live release. Reclaim storage
when the registry's total use passes 400 MB.
