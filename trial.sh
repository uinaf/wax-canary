set -eu
cd dist
case "$(uname -sm)" in
  'Linux x86_64') arch=x64 ;;
  'Linux aarch64') arch=arm64 ;;
  *) exit 1 ;;
esac
version=${VERSION:-$(sed -n 's/^priv fn version() -> str { "\([0-9.]*\)" }$/\1/p' ../main.blood)}
archive=wax-canary-$version-linux-$arch.tar.gz
tar -czf "$archive" wax-canary
sha256sum "$archive" > SHA256SUMS
trial=$(mktemp -d)
trap 'rm -rf "$trial"' EXIT
cp "$archive" SHA256SUMS "$trial/"
cd "$trial"
sha256sum -c SHA256SUMS
tar -xzf "$archive" wax-canary
help=$(./wax-canary --help)
test "$help" = "Usage: wax-canary --help | --version [--json] | --revision | --build-info | --target | --archive | --archive-url"
status=0
./wax-canary --help extra >out 2>err || status=$?
test "$status" = 2
test ! -s out
test "$(cat err)" = "$help"
test "$(./wax-canary --version)" = "wax-canary $version"
test "$(./wax-canary --version --json)" = "{\"version\":\"$version\"}"
test "$(./wax-canary --build-info)" = "{\"version\":\"$version\",\"revision\":\"$(./wax-canary --revision)\"}"
if test -n "${VERSION:-}"; then
  test "$(./wax-canary --archive)" = "$archive"
  test "$(./wax-canary --archive-url)" = "https://github.com/uinaf/wax-canary/releases/download/v$version/$archive"
  test "$(./wax-canary --target)" = "linux-$arch"
  test "$(./wax-canary --revision)" = "$GITHUB_SHA"
else
  test "$(./wax-canary --archive)" = local
  test "$(./wax-canary --archive-url)" = local
  test "$(./wax-canary --target)" = local
  test "$(./wax-canary --revision)" = unversioned
fi
if test -n "${GITHUB_OUTPUT:-}"; then
  printf 'digest=%s\n' "$(cut -d ' ' -f 1 SHA256SUMS)" >> "$GITHUB_OUTPUT"
fi
printf x >> "$archive"
if sha256sum -c SHA256SUMS --status; then exit 1; fi
printf 'Installed wax-canary %s; rejected a changed archive.\n' "$version"
