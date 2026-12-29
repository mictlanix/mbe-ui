#!/usr/bin/env bash
# shellcheck disable=SC2034,SC2153,SC2154  # shares variables with tool/release.sh
# Web hosting on DigitalOcean App Platform (spec 093). Sourced after lib.sh;
# defines functions and variables only. doctl reads its credential from
# DIGITALOCEAN_ACCESS_TOKEN; nothing here prints it or writes it to disk.

REGISTRY="mictlanix"
REPOSITORY="mbe-web"
IMAGE_REPO="registry.digitalocean.com/$REGISTRY/$REPOSITORY"
DEPLOY_TIMEOUT=300
CONFIRM_TIMEOUT=120
KEEP_RELEASES=3
RECLAIM_ABOVE=400000000 # bytes; the free plan holds about 524 million
SITE_URL=""

# --- release tags: <deployment>-<x.y.z>-<build>[-dirty] ----------------------
# Pure functions, covered by hosting_test.sh. They read tags on stdin.

# This deployment's tags, newest build first. Requiring x.y.z keeps `demo` from
# matching `demo-2-1.0.0-5`.
release_tags() { # release_tags DEPLOYMENT
  { grep -E "^$1-[0-9]+\.[0-9]+\.[0-9]+-[0-9]+(-dirty)?$" || true; } |
    sed -E 's/^(.*-([0-9]+)(-dirty)?)$/\2 \1/' | sort -k1,1nr | cut -d' ' -f2-
}

tag_build() { printf '%s\n' "$1" | sed -E 's/^.*-([0-9]+)(-dirty)?$/\1/'; }
tag_version() { printf '%s\n' "$1" | sed -E 's/^.*-([0-9]+\.[0-9]+\.[0-9]+)-[0-9]+(-dirty)?$/\1/'; }

find_tag() { # find_tag BUILD: the tag with that build, or return 1
  local t
  while IFS= read -r t; do
    if [[ "$(tag_build "$t")" == "$1" ]]; then
      printf '%s\n' "$t"
      return 0
    fi
  done
  return 1
}

# Tags (newest first) beyond the first KEEP, never the live one.
releases_to_delete() { # releases_to_delete LIVE_TAG KEEP
  local t n=0
  while IFS= read -r t; do
    [[ -n "$t" ]] || continue
    n=$((n + 1))
    if [[ $n -gt $2 && "$t" != "$1" ]]; then printf '%s\n' "$t"; fi
  done
}

# --- deployment and app -----------------------------------------------------

app_spec_file() { printf 'deploy/%s.app.yaml' "$DEPLOYMENT"; }
is_hosted() { [[ -f "$REPO_ROOT/$(app_spec_file)" ]]; }
app_name() { sed -n 's/^name: *\([^ #]*\).*/\1/p' "$REPO_ROOT/$(app_spec_file)"; }

app_json() { # the deployment's app, or nothing if it does not exist yet
  local apps
  apps="$(doctl apps list -o json)" || return 1
  jq -c --arg n "$(app_name)" '(. // [])[] | select(.spec.name == $n)' <<<"$apps"
}

active_tag() { # active_tag APP_JSON
  jq -r '.active_deployment.spec.services[0].image.tag // empty' <<<"$1"
}

registry_tags() { # every tag in the repository, one per line
  doctl registry repository list-tags "$REPOSITORY" -o json 2>/dev/null |
    jq -r '(. // [])[]? | .tag // empty | select(. != "")'
}

# --- preflight --------------------------------------------------------------

preflight_hosting_account() {
  local before=${#PROBLEMS[@]}
  require_tool doctl
  require_tool jq
  require_tool curl
  require_env DIGITALOCEAN_ACCESS_TOKEN
  [[ ${#PROBLEMS[@]} -eq $before ]] || return 0
  doctl account get >/dev/null 2>&1 ||
    problem "DigitalOcean did not accept DIGITALOCEAN_ACCESS_TOKEN (expired, revoked or no network)"
}

preflight_publish() {
  local before=${#PROBLEMS[@]} spec tag tags name same
  spec="$(app_spec_file)"
  preflight_hosting_account
  require_tool docker
  [[ ${#PROBLEMS[@]} -eq $before ]] || return 0

  docker info >/dev/null 2>&1 || problem "Docker is not running"

  # The name decides which site is updated: a file copied from another
  # deployment must not overwrite that deployment's site.
  name="$(app_name)"
  [[ -n "$name" ]] || problem "$spec: name is missing"
  same="$(grep -lE "^name: *$name *(#.*)?$" deploy/*.app.yaml | grep -vxF "$spec" || true)"
  [[ -z "$same" ]] || problem "$spec: name $name is already used by $same"
  grep -qE "^ *repository: *$REPOSITORY *$" "$spec" || problem "$spec: repository must be $REPOSITORY"
  grep -qE '^ *tag: *__TAG__ *$' "$spec" || problem "$spec: tag must be __TAG__ (the script fills it in)"
  ! grep -qE '^ *deploy_on_push:' "$spec" || problem "$spec: remove deploy_on_push; only the release script deploys"
  doctl apps spec validate --schema-only "$spec" >/dev/null 2>&1 || problem "$spec is not a valid app spec"

  if doctl registry garbage-collection get-active >/dev/null 2>&1; then
    problem "a registry clean-up is running and blocks uploads; try again in about 20 minutes"
  fi
  tag="$DEPLOYMENT-$(version_name)-$BUILD"
  tags="$(registry_tags)" || tags="" # nothing uploaded yet is not a problem
  if grep -qxE "${tag//./\\.}(-dirty)?" <<<"$tags"; then
    problem "release $tag already exists; wait a minute for a new build number"
  fi
}

# --- publish ----------------------------------------------------------------

package_and_push() { # package_and_push TAG
  local image="$IMAGE_REPO:$1" host conf rc=0
  info "packaging $image"
  # Attestations off: they would add untagged manifests, and deleting the
  # release would leave its image behind (research R1).
  docker build -q --platform linux/amd64 --provenance=false --sbom=false \
    -f tool/release/web/Dockerfile --build-context conf=tool/release/web \
    --label "org.opencontainers.image.revision=$SHA" \
    -t "$image" build/web >/dev/null || die "package: could not build the image"

  # A private, short-lived Docker config, so no registry credential stays in
  # ~/.docker. The daemon's address normally comes from that config, so read it
  # first.
  host="${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}')}"
  conf="$(mktemp -d)"
  TMP_DIRS+=("$conf")
  info "uploading $1"
  doctl registry docker-config "$REGISTRY" --read-write --expiry-seconds 900 >"$conf/config.json" ||
    die "push: could not get a registry credential"
  DOCKER_CONFIG="$conf" DOCKER_HOST="$host" docker push -q "$image" >/dev/null || rc=$?
  rm -rf "$conf"
  docker image rm "$image" >/dev/null 2>&1 || true
  [[ $rc -eq 0 ]] || die "push: the registry refused the image (storage full, or a clean-up running?)"
}

# Point the app at TAG and wait until it is the live release. SPEC is a complete
# app spec that already names TAG. Returns 1 if the host rejected it, 2 if it
# ran out of time. Callers use `|| rc=$?`, which turns `set -e` off in here.
deploy_tag() { # deploy_tag TAG SPEC
  local tag="$1" spec="$2" app id="" old='[]' list phases deadline
  app="$(app_json)" || return 1
  if [[ -n "$app" ]]; then
    id="$(jq -r .id <<<"$app")"
    list="$(doctl apps list-deployments "$id" -o json)" || return 1
    old="$(jq -c '[(. // [])[].id]' <<<"$list")"
  fi

  info "deploying $tag to $(app_name)"
  doctl apps create --spec "$spec" --upsert --update-sources >/dev/null || return 1

  deadline=$((SECONDS + DEPLOY_TIMEOUT))
  while [[ $SECONDS -lt $deadline ]]; do
    app="$(app_json)" || app=""
    if [[ -n "$app" ]]; then
      id="$(jq -r .id <<<"$app")"
      if [[ "$(active_tag "$app")" == "$tag" ]]; then
        SITE_URL="$(jq -r '.default_ingress // empty' <<<"$app")"
        [[ -n "$SITE_URL" ]] && return 0
      fi
      # Only deployments this run started: a restore reuses a tag, and an old
      # failure with it must not count.
      list="$(doctl apps list-deployments "$id" -o json)" || list='[]'
      phases="$(jq -r --argjson old "$old" --arg t "$tag" \
        '(. // [])[] | select(.id as $i | $old | index($i) | not)
         | select(.spec.services[0].image.tag == $t) | .phase' <<<"$list")"
      if grep -qxE 'ERROR|CANCELED' <<<"$phases"; then return 1; fi
    fi
    sleep 5
  done
  return 2
}

# The public address must serve this build, with the types browsers insist on.
confirm_live() { # confirm_live BUILD [PREVIOUS_BUILD]
  local build="$1" hint="" served="" deadline path want got entry
  [[ -z "${2:-}" ]] || hint="; to go back: tool/release.sh web $DEPLOYMENT --restore $2"
  info "confirming build $build at $SITE_URL"
  deadline=$((SECONDS + CONFIRM_TIMEOUT))
  while :; do
    served="$(curl -fsS -m 10 "$SITE_URL/version.json" 2>/dev/null | jq -r '.build_number // empty' 2>/dev/null)" || served=""
    [[ "$served" == "$build" ]] && break
    [[ $SECONDS -lt $deadline ]] || die "confirm: $SITE_URL serves build '${served:-none}', not $build$hint"
    sleep 3
  done
  for entry in "/ text/html" \
    "/main.dart.js application/javascript" \
    "/main.dart.mjs application/javascript" \
    "/main.dart.wasm application/wasm" \
    "/pdfjs/pdf.worker.min.mjs application/javascript"; do
    path="${entry%% *}"
    want="${entry#* }"
    got="$(curl -sS -m 30 -o /dev/null -w '%{http_code} %{content_type}' "$SITE_URL$path" 2>/dev/null)" || got="no answer"
    [[ "$got" == "200 $want"* ]] || die "confirm: $path answered '$got', expected '200 $want'$hint"
  done
}

# Delete a release's image from the registry, unless another tag shares it.
delete_release() { # delete_release TAG
  local json digest
  json="$(doctl registry repository list-tags "$REPOSITORY" -o json)" || return 1
  digest="$(jq -r --arg t "$1" '(. // [])[] | select(.tag == $t) | .manifest_digest' <<<"$json")" || return 1
  [[ -n "$digest" ]] || return 1
  [[ "$(jq --arg d "$digest" '[.[] | select(.manifest_digest == $d)] | length' <<<"$json")" == "1" ]] || return 1
  doctl registry repository delete-manifest "$REPOSITORY" "$digest" --force >/dev/null
}

# Keep the newest releases and the live one. The release is already live, so
# nothing here may fail it: every problem is a warning.
clean_up_releases() {
  local app live tags t used
  app="$(app_json)" || app=""
  [[ -z "$app" ]] || live="$(active_tag "$app")"
  if [[ -z "${live:-}" ]]; then
    warn "old releases not removed: could not tell which release is live"
    return 0
  fi
  tags="$(registry_tags | release_tags "$DEPLOYMENT")" || tags=""
  while IFS= read -r t; do
    [[ -n "$t" ]] || continue
    if delete_release "$t"; then info "removed old release $t"; else warn "could not remove old release $t"; fi
  done <<<"$(releases_to_delete "$live" "$KEEP_RELEASES" <<<"$tags")"

  # Deleting only unlists an image; reclaiming its storage blocks uploads for about
  # 15 minutes, so do it rarely. Never with --include-untagged-manifests.
  used="$(doctl registry get -o json | jq -r '.[0].storage_usage_bytes // 0')" || used=0
  if [[ "$used" =~ ^[0-9]+$ && $used -gt $RECLAIM_ABOVE ]]; then
    if doctl registry garbage-collection start "$REGISTRY" --force >/dev/null; then
      info "reclaiming registry storage; uploads are blocked for about 15 minutes"
    else
      warn "could not start reclaiming registry storage"
    fi
  fi
}

publish_hosted() {
  local tag="$DEPLOYMENT-$VERSION-$BUILD" app previous="" spec rc=0
  [[ "$SHA" != *-dirty ]] || tag="$tag-dirty"
  app="$(app_json)" || die "deploy: could not read the app list"
  [[ -z "$app" ]] || previous="$(active_tag "$app")"
  [[ -z "$previous" ]] || previous="$(tag_build "$previous")"

  package_and_push "$tag"

  spec="$(mktemp -d)"
  TMP_DIRS+=("$spec")
  sed "s/__TAG__/$tag/" "$(app_spec_file)" >"$spec/app.yaml"
  deploy_tag "$tag" "$spec/app.yaml" || rc=$?
  case $rc in
    0) ;;
    2) die "deploy: $tag was not live after ${DEPLOY_TIMEOUT}s; it may still go live. Check the app in the DigitalOcean console" ;;
    *)
      # Never live: it must not be offered for restoring, nor push a good one out.
      delete_release "$tag" || warn "could not delete the rejected release $tag from the registry"
      die "deploy: DigitalOcean rejected $tag; the site keeps its previous release"
      ;;
  esac

  confirm_live "$BUILD" "$previous"
  DESTINATION="$SITE_URL"
  clean_up_releases || warn "old releases were not cleaned up"
}

# --- list and restore -------------------------------------------------------

list_releases() {
  local app live="" json tags t at mark
  app="$(app_json)" || die "could not read the app list"
  [[ -z "$app" ]] || live="$(active_tag "$app")"
  json="$(doctl registry repository list-tags "$REPOSITORY" -o json)" || die "could not read the registry"
  tags="$(jq -r '(. // [])[] | .tag // empty' <<<"$json" | release_tags "$DEPLOYMENT")"
  printf '%-8s %-8s %-21s %s\n' BUILD VERSION PUBLISHED LIVE
  while IFS= read -r t; do
    [[ -n "$t" ]] || continue
    at="$(jq -r --arg t "$t" '[.[] | select(.tag == $t) | .updated_at][0]' <<<"$json")"
    mark=""
    [[ "$t" != "$live" ]] || mark="*"
    printf '%-8s %-8s %-21s %s\n' "$(tag_build "$t")" "$(tag_version "$t")" "$at" "$mark"
  done <<<"$tags"
}

# Make an earlier release live. Starts from the app's live settings and changes
# only the image tag, so it works from any branch or a dirty tree.
restore_release() { # restore_release BUILD
  local build="$1" tags tag app id rc=0
  tags="$(registry_tags | release_tags "$DEPLOYMENT")" || die "could not read the registry"
  if ! tag="$(find_tag "$build" <<<"$tags")"; then
    printf '[release] error: %s has no release with build %s; nothing changed. Available:\n' "$DEPLOYMENT" "$build" >&2
    list_releases >&2
    exit 3
  fi
  app="$(app_json)" || die "deploy: could not read the app list"
  [[ -n "$app" ]] || die "deploy: $(app_name) does not exist; publish a release first"
  id="$(jq -r .id <<<"$app")"

  # This mode exits before release.sh installs its own cleanup trap.
  RESTORE_DIR="$(mktemp -d)"
  trap 'rm -rf "$RESTORE_DIR"' EXIT
  doctl apps spec get "$id" --format json |
    jq --arg t "$tag" '.services[0].image.tag = $t' >"$RESTORE_DIR/app.json" ||
    die "deploy: could not read the app's settings"
  deploy_tag "$tag" "$RESTORE_DIR/app.json" || rc=$?
  case $rc in
    0) ;;
    2) die "deploy: $tag was not live after ${DEPLOY_TIMEOUT}s; it may still go live. Check the app in the DigitalOcean console" ;;
    *) die "deploy: DigitalOcean rejected $tag; the site keeps its current release" ;;
  esac
  confirm_live "$build"
  printf 'RESTORED deployment=%s platform=web version=%s build=%s destination=%s\n' \
    "$DEPLOYMENT" "$(tag_version "$tag")" "$build" "$SITE_URL"
}
