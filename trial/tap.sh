set -euo pipefail
payload=$PWD/payload
source_sha=$(git -C cli rev-parse HEAD)
version=$(sed -n 's/^priv fn version() -> str { "\([0-9.]*\)" }$/\1/p' cli/main.blood)
archive=wax-canary-$version-linux-x64.tar.gz
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
cp -R "$payload" input
prepare=("$RUNNER_TEMP/wax-preview" prepare uinaf/wax-canary "v$version" "$source_sha" SHA256SUMS "$archive")
printf x >> "input/$archive"
status=0
"${prepare[@]}" > rejected.json || status=$?
test "$status" = 1
jq -e '. == {"state":"conflict"}' rejected.json
test ! -e verified.json
cp "$payload/$archive" "input/$archive"
"${prepare[@]}" | jq -e '. == {"state":"complete"}'
jq -e --arg tag "v$version" --arg sha "$source_sha" --arg name "$archive" \
  --arg archive "$(sha256sum "input/$archive" | cut -d ' ' -f 1)" \
  --arg manifest "$(sha256sum input/SHA256SUMS | cut -d ' ' -f 1)" \
  '. == {repo:"uinaf/wax-canary",tag:$tag,sha:$sha,assets:[
    {name:$name,digest:("sha256:"+$archive)}, {name:"SHA256SUMS",digest:("sha256:"+$manifest)}]}' verified.json
printf '* Wax prepared the unsigned archive for `%s` and rejected changed bytes.\n' "$source_sha" >> "$GITHUB_STEP_SUMMARY"
cd "$payload"
checksum=$(sha256sum "$archive")
test "$checksum" = "$(cat SHA256SUMS)"
tar -xzf "$archive" wax-canary
test "$(./wax-canary --version)" = "wax-canary $version"
tap_sha=b97d00d10f385f9e21820e285cba051c463c6bc7
brew tap uinaf/wax-canary
cd "$(brew --repository uinaf/wax-canary)"
git checkout --detach "$tap_sha"
GITHUB_SHA="$tap_sha" sh trial/install.sh "$payload"
printf '* Linux Homebrew: tap `%s`, tested archive `%s`, installed bytes matched.\n' "$tap_sha" "$checksum" >> "$GITHUB_STEP_SUMMARY"
