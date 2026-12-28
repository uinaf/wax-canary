set -eu
test "$(uname -sm)" = "Darwin arm64"
case "$1" in
  unsigned)
    test "$(dist/wax-canary --target)" = macos-arm64
    test "$(dist/wax-canary --version)" = "wax-canary $VERSION"
    test "$(dist/wax-canary --version --json)" = "{\"version\":\"$VERSION\"}"
    test "$(dist/wax-canary --revision)" = "$GITHUB_SHA"
    test "$(dist/wax-canary --archive-url)" = "https://github.com/uinaf/wax-canary/releases/download/v$VERSION/wax-canary-$VERSION-macos-arm64.tar.gz"
    shasum -a 256 dist/wax-canary
    ;;
  signed)
    archive=payload/wax-canary-$VERSION-macos-arm64.tar.gz
    test "$(tar -tzf "$archive")" = wax-canary
    mkdir installed
    tar -xzf "$archive" -C installed
    file=installed/wax-canary
    test -f "$file" && test ! -L "$file"
    test "$(lipo -archs "$file")" = arm64
    id=dev.uinaf.wax-canary
    team=54QY62678F
    engine/wax verify-macos "$file" "$id" "$team"
    codesign --verify --strict --all-architectures --check-notarization -R="identifier \"$id\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\" and notarized" "$file"
    if engine/wax verify-macos "$file" "$id" 0000000000; then exit 1; fi
    if engine/wax verify-macos "$file" "$id.other" "$team"; then exit 1; fi
    test "$("$file" --version)" = "wax-canary $VERSION"
    test "$("$file" --version --json)" = "{\"version\":\"$VERSION\"}"
    test "$("$file" --revision)" = "$GITHUB_SHA"
    test "$("$file" --target)" = macos-arm64
    test "$("$file" --archive)" = "${archive##*/}"
    test "$("$file" --archive-url)" = "https://github.com/uinaf/wax-canary/releases/download/v$VERSION/${archive##*/}"
    shasum -a 256 "$archive" "$file"
    if test -n "${GITHUB_OUTPUT:-}"; then
      printf 'digest=%s\n' "$(shasum -a 256 "$archive" | cut -d ' ' -f 1)" >> "$GITHUB_OUTPUT"
    fi
    printf 'Verified Developer ID, notarization and version. Rejected the wrong team and identifier.\n'
    ;;
  *) exit 2 ;;
esac
