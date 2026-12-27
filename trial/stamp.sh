set -eu
printf '%s\n' "$VERSION" | grep -Ex '(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)' >/dev/null
case "$VERSION" in *[!0-9.]*) exit 1 ;; esac
grep -Fx 'priv fn version() -> str { "0.1.0" }' main.blood >/dev/null
sed "s/\"0\\.1\\.0\"/\"$VERSION\"/" main.blood > main.blood.new
mv main.blood.new main.blood
