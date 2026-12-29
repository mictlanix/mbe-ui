#!/usr/bin/env bash
# Tests for the pure functions of hosting.sh (spec 093). Touches no network.
#   tool/release/hosting_test.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
# shellcheck source-path=SCRIPTDIR source=lib.sh
source tool/release/lib.sh
# shellcheck source-path=SCRIPTDIR source=hosting.sh
source tool/release/hosting.sh

COUNT=0
expect() { # expect NAME ACTUAL EXPECTED
  [[ "$2" == "$3" ]] || die "test failed: $1
  expected: $3
  actual:   $2"
  COUNT=$((COUNT + 1))
}

TAGS="demo-1.0.0-999
demo-2-1.0.0-5

demo-1.0.0-1000-dirty
cm-1.0.0-2000
demo-1.2.10-1001
demo-latest"

DEPLOYMENT=demo
expect "app name comes from the settings file" "$(app_name)" "xbe-app-test"

expect "own tags only, newest build first" "$(release_tags demo <<<"$TAGS")" "demo-1.2.10-1001
demo-1.0.0-1000-dirty
demo-1.0.0-999"
expect "deployment name with a dash and digit" "$(release_tags demo-2 <<<"$TAGS")" "demo-2-1.0.0-5"
expect "no releases" "$(release_tags other <<<"$TAGS")" ""

expect "build" "$(tag_build demo-1.0.0-999)" "999"
expect "build, dirty" "$(tag_build demo-1.0.0-1000-dirty)" "1000"
expect "build, dashed name" "$(tag_build demo-2-1.0.0-5)" "5"
expect "version" "$(tag_version demo-1.2.10-1001)" "1.2.10"
expect "version, dirty and dashed name" "$(tag_version demo-2-1.0.0-5-dirty)" "1.0.0"

expect "find a build" "$(find_tag 1000 <<<"$(release_tags demo <<<"$TAGS")")" "demo-1.0.0-1000-dirty"
if find_tag 5 <<<"$(release_tags demo <<<"$TAGS")"; then die "test failed: found another deployment's build"; fi

FIVE="demo-1.0.0-5
demo-1.0.0-4
demo-1.0.0-3
demo-1.0.0-2
demo-1.0.0-1"
expect "delete beyond the newest 3" "$(releases_to_delete demo-1.0.0-5 3 <<<"$FIVE")" "demo-1.0.0-2
demo-1.0.0-1"
expect "never delete an old live release" "$(releases_to_delete demo-1.0.0-1 3 <<<"$FIVE")" "demo-1.0.0-2"
expect "nothing to delete at the limit" "$(releases_to_delete demo-1.0.0-5 5 <<<"$FIVE")" ""
expect "nothing to delete without releases" "$(releases_to_delete demo-1.0.0-5 3 <<<"")" ""
expect "never another deployment's" "$(release_tags demo <<<"$FIVE
cm-1.0.0-9
demo-2-1.0.0-8
cm-1.0.0-0" | releases_to_delete demo-1.0.0-5 4)" "demo-1.0.0-1"

printf 'hosting_test: %d checks passed\n' "$((COUNT + 1))"
