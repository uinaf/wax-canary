set -euo pipefail
payload=$PWD/payload
cd "$payload"
archive=wax-canary-0.1.0-linux-x64.tar.gz
checksum=$(sha256sum "$archive")
test "$checksum" = "$(cat SHA256SUMS)"
tar -xzf "$archive" wax-canary
test "$(./wax-canary --version)" = 'wax-canary 0.1.0'
tap_sha=b97d00d10f385f9e21820e285cba051c463c6bc7
brew tap uinaf/wax-canary
cd "$(brew --repository uinaf/wax-canary)"
git checkout --detach "$tap_sha"
GITHUB_SHA="$tap_sha" sh trial/install.sh "$payload"
printf '* Linux Homebrew: tap `%s`, tested archive `%s`, installed bytes matched.\n' "$tap_sha" "$checksum" >> "$GITHUB_STEP_SUMMARY"
