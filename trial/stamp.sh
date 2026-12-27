set -eu
printf '%s\n' "$VERSION" | grep -Ex '(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)' >/dev/null
case "$VERSION" in *[!0-9.]*) exit 1 ;; esac
test "$(git rev-parse HEAD)" = "$GITHUB_SHA"
test "${#GITHUB_SHA}" = 40
case "$GITHUB_SHA" in *[!0-9a-f]*) exit 1 ;; esac
grep -Fx 'priv fn version() -> str { "0.1.0" }' main.blood >/dev/null
grep -Fx 'priv fn revision() -> str { "unversioned" }' main.blood >/dev/null
sed -e "s/\"0\\.1\\.0\"/\"$VERSION\"/" -e "s/\"unversioned\"/\"$GITHUB_SHA\"/" main.blood > main.blood.new
mv main.blood.new main.blood
