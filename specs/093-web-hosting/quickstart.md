# Quickstart: validating web hosting (093)

**Before starting**: `source ~/.config/mbe/release.env`, Docker Desktop running, a
clean tree. These steps publish to the real demo site. See the
[CLI contract](contracts/release-cli.md) and [data model](data-model.md).

## Q1. Local checks (nothing leaves the machine)

Needs a clean, committed tree: with uncommitted changes every release command exits 3.

```bash
shellcheck tool/release.sh tool/release/*.sh && tool/release/hosting_test.sh
env -u DIGITALOCEAN_ACCESS_TOKEN tool/release.sh web demo               # exit 3, names the variable
env -u DIGITALOCEAN_ACCESS_TOKEN tool/release.sh web demo --build-only  # exit 0, as today
env -u DIGITALOCEAN_ACCESS_TOKEN tool/release.sh web cm                 # exit 0, says it is not hosted
tool/release.sh ios demo --releases                                     # exit 2
```

## Q2. Publish without interruption (US1; SC-001, SC-003, SC-004)

In another terminal, record a request every 2 seconds:

```bash
while :; do curl -s -o /dev/null -m 5 -w '%{http_code}\n' https://mbe-web-demo-7bpt7.ondigitalocean.app/; sleep 2; done | tee /tmp/probe.txt
```

Then `time tool/release.sh web demo`. Expect: under 10 minutes; the same address;
the reported build in `version.json`; only `200` in the probe. Reload a tab opened
before the release and confirm it gets the new version. Sign in and open a document
preview.

## Q3. One release is one manifest (research R1)

`doctl registry repository list-manifests mbe-web`: the new release has a single
entry with its tag. Then, **once**, delete the trial's three manifests
(`demo-1.0.0-521463` and the two untagged ones); it is no longer live.

## Q4. List and restore (US2; SC-002)

Publish a second release, then:

```bash
tool/release.sh web demo --releases
time tool/release.sh web demo --restore <first build>   # under 5 minutes
tool/release.sh web demo --restore 1                    # exit 3, prints the list, site unchanged
```

`docker logout` state is untouched: `~/.docker/config.json` has no
`registry.digitalocean.com` entry.

## Q5. A release that cannot start (US1, scenario 4)

On a throwaway commit, break `nginx.conf` and release `demo`. Expect exit `1`
naming the deploy step, the site still serving the earlier build, and the rejected
release gone from `doctl registry repository list-tags mbe-web`. Drop the commit.

## Q6. Clean-up (US3; SC-005)

While rolled back to the oldest release, publish until more than 3 exist. Expect the
3 newest to remain, with the removed ones named. To prove the live one is protected
without 15 full builds, `hosting_test.sh` covers a live release older than the 3
newest. Check that `doctl registry get -o json` shows use falling after a manual
`doctl registry garbage-collection start --force`, and that publishing meanwhile
stops in preflight.

SC-005 is accepted from these results plus the measured size per release.

## Q7. Another deployment (US4; SC-006)

**Creates a second $5 a month app: ask first, delete it afterwards.** Follow only
RELEASING.md to host a temporary deployment. Before that, for free, copy
`demo.app.yaml` without changing its name and confirm that preflight rejects it.

## Results

**2026-12-28, phases 1–3**

| Step | Result |
|---|---|
| Q1 | Pass. Also refused before building: a rejected token, a copied settings file with another site's name, an existing build number. |
| Q2 | Pass. Build 521548 published in 191 s (SC-001). One request a second throughout: 197 of 197 answered `200` (SC-003), same address. The login screen renders in Chrome. **Still by hand**: reload a tab opened before a release; sign in; open a document preview. |
| Q3 | Pass. One manifest, 51 MB. The trial's three manifests were removed. |
| Q5 | Pass. Build 521554, with a broken nginx configuration, was rejected; exit 1 naming the deploy step; the site kept build 521548; the rejected image was deleted. |
