set -eu
printf '%s\n' "$VERSION" | grep -Ex '(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)' >/dev/null
case "$VERSION" in *[!0-9.]*) exit 1 ;; esac
test "$(git rev-parse HEAD)" = "$GITHUB_SHA"
test "${#GITHUB_SHA}" = 40
case "$GITHUB_SHA" in *[!0-9a-f]*) exit 1 ;; esac
grep -Ex 'priv fn version\(\) -> str \{ "[0-9.]+" \}' main.blood >/dev/null
grep -Fx 'priv fn revision() -> str { "unversioned" }' main.blood >/dev/null
case "$(uname -sm)" in
  'Linux x86_64') target=linux-x64 ;;
  'Linux aarch64') target=linux-arm64 ;;
  'Darwin arm64') target=macos-arm64 ;;
  *) exit 1 ;;
esac
grep -Fx 'priv fn target() -> str { "local" }' main.blood >/dev/null
sed -e "/^priv fn version()/s/\"[0-9.]*\"/\"$VERSION\"/" \
  -e "/^priv fn revision()/s/\"unversioned\"/\"$GITHUB_SHA\"/" \
  -e "/^priv fn target()/s/\"local\"/\"$target\"/" main.blood > main.blood.new
mv main.blood.new main.blood
