set -euo pipefail
cd "$(dirname "$0")"
# Two releases, and v0.2.0 between them without one.
good='{"tags":["v0.1.0","v0.2.0","v0.3.0"],"releases":["v0.1.0","v0.3.0"],"skipped":["v0.2.0"],"immutable":true}'
check() {
  local expected=$1 change=$2 input actual
  input=$(jq -nc --argjson good "$good" "\$good | $change")
  actual=$(jq -nr --argjson skipped "$(jq -c .skipped <<< "$input")" \
    --argjson tags "$(jq -c '[[.tags | map({name: .})]]' <<< "$input")" \
    --argjson releases "$(jq -c '.immutable as $i | [[.releases | map({tag_name: ., immutable: $i, draft: false, prerelease: false})]]' <<< "$input")" \
    --argjson local "$(jq -c '[.local // (.tags | unique)]' <<< "$input")" -f inventory.jq | cut -d: -f1 | paste -sd' ' -)
  printf '%s => %s\n' "$change" "${actual:-good}"
  test "$actual" = "$expected"
}
check "" .
check v0.2.0 '.skipped = []'
check v0.2.0 '.skipped = ["v0.9.0"]'
check v0.3.0 '.releases -= ["v0.3.0"]'
check v0.1.0 '.tags -= ["v0.1.0"]'
check v0.3.0 '.tags += ["v0.3.0"]'
check v0.3.0 '.releases += ["v0.3.0"]'
check v0.2.0 '.local = ["v0.1.0", "v0.3.0"]'
check v0.4.0 '.local = .tags + ["v0.4.0"]'
check "v0.1.0 v0.3.0" '.immutable = false'
