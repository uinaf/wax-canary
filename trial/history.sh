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
  test "$(git -C "$dir" rev-parse --is-shallow-repository)" = false
  gh api --paginate --slurp "repos/$repo/tags?per_page=100" > "$RUNNER_TEMP/tags.json"
  gh api --paginate --slurp "repos/$repo/releases?per_page=100" > "$RUNNER_TEMP/releases.json"
  git -C "$dir" tag --list | jq -Rs 'split("\n") | map(select(length > 0)) | sort' > "$RUNNER_TEMP/local.json"
  # Only the newest README of the repository can call a version skipped. The checkout may be older.
  git -C "$dir" show refs/remotes/origin/main:README.md |
    jq -Rs '[scan("(?<![^\n])Version ([0-9]+\\.[0-9]+\\.[0-9]+) stopped halfway and was skipped\\.") | "v" + .[0]]' > "$RUNNER_TEMP/skipped.json"
  problems=$(jq -nr --slurpfile tags "$RUNNER_TEMP/tags.json" --slurpfile releases "$RUNNER_TEMP/releases.json" \
    --slurpfile local "$RUNNER_TEMP/local.json" --argjson skipped "$(cat "$RUNNER_TEMP/skipped.json")" -f cli/trial/inventory.jq)
  if test -n "$problems"; then
    while IFS= read -r problem; do printf '::error::%s %s\n' "$repo" "$problem"; done <<< "$problems"
    exit 1
  fi
  if jq -e '. == [[]]' "$RUNNER_TEMP/releases.json" >/dev/null; then
    jq -e '. == [[]]' "$RUNNER_TEMP/tags.json" >/dev/null
    expected=unresolved
  else
    tag=$(gh api "repos/$repo/releases/latest" --jq .tag_name)
    [[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
    gh release verify "$tag" -R "$repo"
    sha=$(git -C "$dir" rev-parse "refs/tags/$tag^{commit}")
    jq -e --arg tag "$tag" --arg sha "$sha" 'flatten | map(select(.name == $tag and .commit.sha == $sha)) | length == 1' "$RUNNER_TEMP/tags.json" >/dev/null
    gh api "repos/$repo/commits/$sha" | jq -e '.commit.verification.verified' >/dev/null
    expected=skip
  fi
  : > "$RUNNER_TEMP/plan-output"
  status=0
  GITHUB_REPOSITORY="$repo" GITHUB_SHA="$sha" GITHUB_EVENT_NAME=push \
    GITHUB_REF=refs/heads/main GITHUB_RUN_ATTEMPT=1 GITHUB_OUTPUT="$RUNNER_TEMP/plan-output" \
    "$RUNNER_TEMP/wax-preview" plan "$kind" "$dir" > "$RUNNER_TEMP/plan.json" 2> "$RUNNER_TEMP/plan.err" || status=$?
  cat "$RUNNER_TEMP/plan.json"
  jq -e --arg expected "$expected" '. == {state:$expected}' "$RUNNER_TEMP/plan.json" >/dev/null
  if test "$expected" = unresolved; then
    test "$status" = 1
    grep -F 'HTTP 404' "$RUNNER_TEMP/plan.err"
  else
    test "$status" = 0
  fi
  test ! -s "$RUNNER_TEMP/plan-output"
  test ! -e notes.md
  printf '* `%s` at `%s`: simulated push returned `%s`. Draft visibility unproven.\n' "$repo" "$sha" "$expected" >> "$GITHUB_STEP_SUMMARY"
done
