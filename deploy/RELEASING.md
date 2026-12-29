# Releasing

`tool/release.sh` builds a **deployment** (a brand + its app settings) and
publishes it. One command per platform, or all three:

```bash
tool/release.sh web     cm       # build, publish to its site and confirm it is live
tool/release.sh ios     demo     # unsigned archive -> cloud-signed upload -> TestFlight
tool/release.sh android demo     # signed .aab + .apk, NOT published
tool/release.sh all     demo     # all three; one platform failing never hides the others

tool/release.sh ios demo --build-only    # build, never upload/publish/tag
tool/release.sh ios demo --allow-dirty   # release from an uncommitted tree (stated in output)
tool/release.sh ios demo --push-tag      # also push the release tag to origin
tool/release.sh web cm --releases        # web releases that can be restored
tool/release.sh web cm --restore <build>    # make an earlier one live again
tool/release.sh --list                   # valid deployments
tool/release.sh --status                 # which brand the tree is configured for
```

Every run starts with a preflight that lists *all* problems (missing
credential, unknown deployment, dirty tree, non-HTTPS API URL, missing brand
artwork) and exits `3` before building anything. Exit codes: `0` ok, `1` build
or publish failed, `2` usage, `3` preflight failed. Commands never prompt and
never print a secret.

Version name comes from `pubspec.yaml` (`1.0.0` of `1.0.0+1`; the `+n` is
ignored). The build number is minutes since 2026-01-01 UTC, so it only ever
goes up. A successful iOS upload or web release is tagged `<deployment>/<platform>/v<version>-<build>`.

## Files

| File | Purpose |
|---|---|
| `deploy/<deployment>.env` | app settings (`API_BASE_URL`, locale, formatting, brand tokens) passed with `--dart-define-from-file`; see `deploy/README.md` |
| `deploy/<deployment>.release` | release settings: `BRAND` |
| `deploy/<deployment>.app.yaml` | optional: hosting settings; its presence publishes the web app and starts a monthly charge |
| `deploy/brands/<brand>/brand.properties` | native identity: bundle/application id, display name, iOS team, web title/short name/theme color |
| `deploy/brands/<brand>/overlay/` | the brand's icons and splash (non-default brands only) |

The white-label brand is `mbe` and the first deployment is `demo`
(`API_BASE_URL=https://test.api.mbe.mictlanix.com`). The API URL must be
`https://` for a release.

The Casa Maestra brand is `xbe.cm` (spec 077) and its deployment is `cm`
(a deployment name allows only `a-z`, `0-9` and `-`; a brand name may contain
a dot). It uses the test API too, and it owns the hosted site,
https://test.mbe.mictlanix.com. `demo` web builds are not published. To give the site
back to `demo`, rename `deploy/cm.app.yaml` to `deploy/demo.app.yaml`.

`tool/release.sh` passes `--dart-define=BRAND_ID=<BRAND>` to every build, which
is how the app picks its colors, fonts and logos (`mbe` resolves to the
default XBE brand). Never set `BRAND_ID` in a deployment `.env`: the preflight
refuses it, so the `.release` file stays the one source of truth.

## Credentials

Never committed, never in `.env`. Keep them outside the repo and export them
before releasing, for example from `~/.config/mbe/release.env` (mode 600) that
you `source`:

```bash
# iOS (TestFlight)
export MBE_ASC_KEY_ID=...        # App Store Connect API key id
export MBE_ASC_ISSUER_ID=...     # issuer id (UUID)
export MBE_ASC_KEY_PATH=~/.private_keys/AuthKey_<KEYID>.p8

# Android upload key
export MBE_ANDROID_KEYSTORE_PATH=~/.config/mbe/upload-keystore.jks
export MBE_ANDROID_KEYSTORE_PASSWORD=...
export MBE_ANDROID_KEY_ALIAS=upload
export MBE_ANDROID_KEY_PASSWORD=...

# Web hosting (DigitalOcean, Mictlanix team)
export DIGITALOCEAN_ACCESS_TOKEN=...
```

Key and keystore files must live **outside** the repository; the preflight
rejects a path inside it.

### Keeping them in `pass`

With [pass](https://www.passwordstore.org/) the `release.env` above holds no
secrets, only lookups. One-time setup (needs a GPG key; on macOS install
`pinentry-mac` so GPG can prompt):

```bash
gpg --full-generate-key                       # ECC / Curve 25519
pass init <your-gpg-email>

pass insert mbe/android/keystore-password     # prompts; never in shell history
pass insert mbe/android/key-password
echo upload | pass insert -e mbe/android/key-alias
base64 < ~/.config/mbe/upload-keystore.jks | pass insert -m mbe/android/upload-keystore.jks.b64

echo <KEYID> | pass insert -e mbe/ios/asc-key-id
pass insert mbe/ios/asc-issuer-id
pass insert -m mbe/ios/AuthKey_<KEYID>.p8 < ~/.private_keys/AuthKey_<KEYID>.p8

pass insert mbe/digitalocean/api-token        # Mictlanix team token; scopes under One-time setup
```

`~/.config/mbe/release.env` (mode 600) then becomes:

```bash
export MBE_ASC_KEY_ID="$(pass show mbe/ios/asc-key-id)"
export MBE_ASC_ISSUER_ID="$(pass show mbe/ios/asc-issuer-id)"
export MBE_ASC_KEY_PATH=~/.private_keys/AuthKey_<KEYID>.p8
export MBE_ANDROID_KEYSTORE_PATH=~/.config/mbe/upload-keystore.jks
export MBE_ANDROID_KEYSTORE_PASSWORD="$(pass show mbe/android/keystore-password)"
export MBE_ANDROID_KEY_ALIAS="$(pass show mbe/android/key-alias)"
export MBE_ANDROID_KEY_PASSWORD="$(pass show mbe/android/key-password)"
export DIGITALOCEAN_ACCESS_TOKEN="$(pass show mbe/digitalocean/api-token)"
```

`doctl` reads `DIGITALOCEAN_ACCESS_TOKEN` directly, so skip `doctl auth init`:
it would save the token unencrypted in doctl's config file. Check it with
`doctl account get`.

The scripts need the `.jks` and `.p8` as files; `pass` keeps encrypted copies.
On a new Mac, restore them with
`pass show mbe/android/upload-keystore.jks.b64 | base64 -d > ~/.config/mbe/upload-keystore.jks`
and `pass show mbe/ios/AuthKey_<KEYID>.p8 > ~/.private_keys/AuthKey_<KEYID>.p8`
(mode 600). Back up the GPG private key itself; without it the store cannot
be decrypted.

## Deploying

From a clean, committed tree:

```bash
source ~/.config/mbe/release.env              # pass may prompt for the GPG passphrase
tool/release.sh --list                        # pick a deployment

# iOS: builds and uploads; the build appears in TestFlight after processing
tool/release.sh ios demo

# Android: signed .aab + .apk; publish the APK for side-loading
tool/release.sh android demo
scp build/app/outputs/flutter-apk/app-release.apk <user>@<host>:/var/www/<site>/mbe-demo.apk
ssh <user>@<host> chmod 644 /var/www/<site>/mbe-demo.apk

# Web: builds, publishes and confirms; needs Docker running
tool/release.sh web cm
```

Then check the result: the build in App Store Connect → TestFlight, and
`curl -sI https://<site>/mbe-demo.apk` returns `200`. The web release checks its
own build number on the public site before it reports success.

### Web releases

A release takes about 3 minutes and does not interrupt the site; for a few
seconds visitors may get either version. If the new version cannot start,
DigitalOcean keeps the previous one and the command exits `1`.

To undo a release that went live but is wrong:

```bash
tool/release.sh web cm --releases             # * marks the live one
tool/release.sh web cm --restore <build>      # no rebuild; works from any branch
```

Restoring changes only the web app, not the API or its data. The 3 newest releases
are kept, plus the live one. When the registry passes 400 MB the script also
reclaims storage, which blocks uploads (not the sites) for about 15 minutes.

A deployment without `deploy/<deployment>.app.yaml` is built but not published. To
serve it from your own web server, copy `build/web/`:
`rsync -av --delete --exclude mbe-demo.apk build/web/ <user>@<host>:/var/www/<site>/`
(the exclude keeps an APK published there). For a hosted deployment, build with
`--build-only` first.

## One-time setup

**iOS**
1. Register the App ID `com.mictlanix.mbe` and create the App Store Connect app
   record (done for the white-label app). Casa Maestra (`xbe.cm`) has its own:
   App ID `com.mictlanix.xbe.cm` and record (SKU `xbe-cm`), done 2026-11-21.
2. Users and Access → Integrations → App Store Connect API → Team Keys →
   generate a key with the **Admin** role (cloud-managed distribution signing
   needs it). Download the `.p8` once; keep it in `~/.private_keys/` mode 600.
3. Xcode 26 or newer. No distribution certificate has to be in the keychain.

**Android** (build only; Google Play publishing is not part of this release)
1. Generate the upload key, once, outside the repo:
   `keytool -genkeypair -v -keystore ~/.config/mbe/upload-keystore.jks -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Back the keystore and its passwords up somewhere safe (a password manager).
3. Release builds fail without the four `MBE_ANDROID_*` variables; they are
   never signed with the debug key.

**Web** (DigitalOcean App Platform)
1. Get access to the Mictlanix team in DigitalOcean.
2. API → Tokens → Generate New Token, with an expiry and these custom scopes:
   `account` read; `app` create, read, update (add delete to take sites down);
   `registry` create, read, update, delete. Scopes cannot be edited later. Store it
   as shown under Credentials.
3. Install `doctl` and Docker Desktop (`brew install doctl`; `jq` comes with macOS),
   and keep Docker running while releasing.
4. Once per team, already done:
   `doctl registry create mictlanix --region sfo3 --subscription-tier starter`.
5. The API must allow the web origin for cross-origin requests (CORS). If it
   does not, file an mbe-api issue; do not work around it in the client.

*Host another deployment* (each site adds **$5 a month**: ask whoever pays):
1. Copy `deploy/cm.app.yaml` to `deploy/<deployment>.app.yaml`, choose a new `name`
   and change or remove `domains`. The preflight rejects a name that another
   deployment uses, so a copy can never overwrite another site.
2. Commit, then run `tool/release.sh web <deployment>`. It creates the site and prints
   its address, which stays the same afterwards.

A test and a production site for one customer are two deployments, each with its own
`.env`, `.release` and `.app.yaml`.

*Rename a site or change its domain*: do it in the DigitalOcean console **and** in
`deploy/<deployment>.app.yaml`, before the next release. The script finds the site by
`name`: with a different one it would create a second, paid site. A release also
removes a domain that is missing from the file.

*Take a site down*: delete `deploy/<deployment>.app.yaml` and commit, then
`doctl apps list` and `doctl apps delete <id>`. The charge stops with the app.

*Costs*: $5 a month per site. The registry is on the free plan: one repository for
the whole team and about 500 MB, enough for about five sites. The next plan is $5 a
month. DigitalOcean can also reclaim storage without blocking uploads, a preview
enabled in the console's Container Registry page; the script does not need it.

*Your own web server instead*: it must serve `.wasm` as `application/wasm` and `.mjs`
as JavaScript. Ubuntu's nginx `mime.types` lacks `.mjs`; without it Chrome refuses to
start the WebAssembly build and the PDF preview fails everywhere. Fix it once with
`sudo sed -i 's|^\(\s*application/javascript\s\+\)js;|\1js mjs;|' /etc/nginx/mime.types`
then `sudo nginx -t && sudo systemctl reload nginx`. `tool/release/web/nginx.conf`
is a working configuration.

## What the web build does

`flutter build web --wasm --no-web-resources-cdn`: WebAssembly where the
browser supports it (Chromium browsers today), the JavaScript build otherwise,
chosen by the loader. Everything (including CanvasKit/skwasm) is served from
the site's own origin. If a dependency ever breaks under WebAssembly, drop `--wasm`
in `tool/release/web.sh` and note it in `specs/045-deploy-scripts/research.md`.

After the build the page title, short name, `theme_color`, `background_color`
and the splash background are set from the brand's `brand.properties`. The
manifest `description` is not: it still names Mictlanix Business Essentials.

## Adding a brand

Adding a customer touches only `deploy/` (plus a one-time artwork generation):

1. Create `deploy/brands/<brand>/brand.properties` (copy `mbe`'s; every field
   is required and validated).
2. Add the source artwork in `deploy/brands/<brand>/src/`:
   `app_icon_1024.png`, `android_adaptive_foreground_1024.png`,
   `splash_1024.png`. `WEB_THEME_COLOR` is also the icon background, splash
   ground and web theme color, so pick a ground the logo reads on (Casa
   Maestra uses white: its mark has a navy half).
3. Run `tool/release/brand_artwork.sh <brand>` and commit the generated
   `deploy/brands/<brand>/overlay/`. It runs the icon and splash generators in
   a temporary worktree, so your working tree is never touched.
4. Create `deploy/<deployment>.env` and `deploy/<deployment>.release`
   (`BRAND=<brand>`). If the brand has its own colors, fonts and logos in the
   app, register it in `lib/core/branding/brand_registry.dart` under the same
   name (spec 077).
5. Register the new bundle id with Apple and create its App Store Connect
   record.
6. `tool/release.sh all <deployment> --build-only` and check each artifact's
   name, id and icon; installing two brands side by side gives two apps.

The first non-default brand (Casa Maestra) found that the overlay manifest
missed the Android adaptive-icon foreground, `colors.xml`, the pre-Android-12
splash backgrounds and the night styles; they are listed now. If a new
generator version writes another file, add its glob to
`tool/release/overlay-manifest.txt` or that brand ships MBE artwork there.

During a build the overlay is copied over the tree and restored afterwards
(including on failure). A brand missing any artwork listed in
`tool/release/overlay-manifest.txt` fails the preflight by name; it never
falls back to white-label artwork.

## Troubleshooting

- *Preflight: uncommitted changes* — commit, or pass `--allow-dirty`.
- *A killed run left brand files behind* — `tool/release.sh --status` shows
  generated files; the next run clears them. Overlay files left by a killed run
  show up in `git status`: `git checkout -- . && git clean -fd deploy/ ios android web`
  only after checking they are overlay files.
- *iOS export fails on the unsigned archive* — switch `tool/release/ios.sh` to
  sign at archive time (see `specs/045-deploy-scripts/research.md` R3).
- *Web: a registry clean-up is running* — wait about 15 minutes; the site is not
  affected, and `--restore` still works.
- *Web: the registry refused the image* — storage is probably full. Check with
  `doctl registry get`, then `doctl registry garbage-collection start --force`.
- *Web: not live after 300s* — look at the app's Activity in the DigitalOcean console;
  the release may still go live. Running the command again is safe.
