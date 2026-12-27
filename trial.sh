set -eu
cd dist
archive=wax-canary-0.1.0-linux-x64.tar.gz
test "$(uname -sm)" = 'Linux x86_64'
tar -czf "$archive" wax-canary
sha256sum "$archive" > SHA256SUMS
trial=$(mktemp -d)
trap 'rm -rf "$trial"' EXIT
cp "$archive" SHA256SUMS "$trial/"
cd "$trial"
sha256sum -c SHA256SUMS
tar -xzf "$archive" wax-canary
test "$(./wax-canary --version)" = 'wax-canary 0.1.0'
if test -n "${GITHUB_OUTPUT:-}"; then
  printf 'digest=%s\n' "$(cut -d ' ' -f 1 SHA256SUMS)" >> "$GITHUB_OUTPUT"
fi
printf x >> "$archive"
if sha256sum -c SHA256SUMS --status; then exit 1; fi
printf '%s\n' 'Installed wax-canary 0.1.0; rejected a changed archive.'
