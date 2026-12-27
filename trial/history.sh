set -euo pipefail
printf '## Wax rehearsal\n\nRead-only GitHub requests. No authority to publish.\n\n' >> "$GITHUB_STEP_SUMMARY"
for dir in cli package; do
  case "$dir" in
    cli) repo=uinaf/wax-canary; id=1514157219; kind=cli ;;
    package) repo=uinaf/wax-canary-npm; id=1514157223; kind=npm ;;
  esac
  sha=$(git -C "$dir" rev-parse HEAD)
  gh api "repos/$repo" | jq -e --arg repo "$repo" --argjson id "$id" \
    '.id == $id and .full_name == $repo and .visibility == "public" and .default_branch == "main"' >/dev/null
  for resource in tags releases; do
    gh api --paginate --slurp "repos/$repo/$resource?per_page=100" | jq -e '. == [[]]' >/dev/null
  done
  test "$(git -C "$dir" rev-parse --is-shallow-repository)" = false
  test -z "$(git -C "$dir" tag --list)"
  : > "$RUNNER_TEMP/plan-output"
  status=0
  GITHUB_REPOSITORY="$repo" GITHUB_SHA="$sha" GITHUB_EVENT_NAME=push \
    GITHUB_REF=refs/heads/main GITHUB_RUN_ATTEMPT=1 GITHUB_OUTPUT="$RUNNER_TEMP/plan-output" \
    "$RUNNER_TEMP/wax-preview" plan "$kind" "$dir" > "$RUNNER_TEMP/plan.json" 2> "$RUNNER_TEMP/plan.err" || status=$?
  cat "$RUNNER_TEMP/plan.json"
  test "$status" = 1
  jq -e '. == {"state":"unresolved"}' "$RUNNER_TEMP/plan.json" >/dev/null
  grep -F 'HTTP 404' "$RUNNER_TEMP/plan.err"
  test ! -s "$RUNNER_TEMP/plan-output"
  test ! -e notes.md
  printf '* `%s` at `%s`: simulated push stopped at missing predecessor. Draft visibility unproven.\n' "$repo" "$sha" >> "$GITHUB_STEP_SUMMARY"
done
