set -euo pipefail
cd release
test "$(find . -type f | wc -l)" -eq 5
for target in linux-arm64 linux-x64 macos-arm64; do
  archive=wax-canary-$VERSION-$target.tar.gz
  case "$target" in
    linux-arm64) dir=linux-ARM64-$GITHUB_RUN_ATTEMPT ;;
    linux-x64) dir=linux-X64-$GITHUB_RUN_ATTEMPT ;;
    macos-arm64) dir=mac ;;
  esac
  if test "$dir" = mac; then
    test "$(sha256sum "$dir/$archive")" = "$MAC_SHA  $dir/$archive"
  else
    (cd "$dir" && test "$(sha256sum "$archive")" = "$(cat SHA256SUMS)")
  fi
  mv "$dir/$archive" .
done
sha256sum ./*.tar.gz | sed 's|  \./|  |' > SHA256SUMS
sha256sum -c SHA256SUMS
