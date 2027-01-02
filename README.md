# Wax CLI canary

This public fixture exercises [Wax](https://github.com/uinaf/wax/issues/40) with a small Blood executable.

Run `wax-canary --version` for plain text or `wax-canary --version --json` for a JSON object with a `version` string.

Run `wax-canary --revision` to compare an installed release with its source commit. Local builds report `unversioned`. Verify the archive attestation separately before trusting the binary.

Use `wax-canary --build-info` to read both `version` and `revision` in a single JSON object.

Run `wax-canary --target` to compare the installed binary with its archive platform (`linux-x64`, `linux-arm64` or `macos-arm64`). Unstamped builds report `local`.

Run `wax-canary --archive` for the asset name or `wax-canary --archive-url` for its GitHub download URL. Neither command downloads the file. Unstamped builds report `local`.

Run `mise run verify` on Linux. The trial checks both formats on the extracted binary and rejects changed archive bytes. Local rehearsal builds keep the original fixture version. Release builds use the version from Wax.

The [workflow](.github/workflows/verify.yml) has read-only access. Its artifact is an unsigned rehearsal. Signing, notarization and installation from the [isolated tap](https://github.com/uinaf/homebrew-wax-canary) require separate evidence.

## Rehearse the published Wax binary

Run `gh workflow run verify.yml -R uinaf/wax-canary` and open the [run summary](https://github.com/uinaf/wax-canary/actions/workflows/verify.yml).

The [rehearsal](.github/workflows/rehearse.yml) verifies the pinned release, simulates main pushes against both public histories and runs Wax through the socket lab. It checks the [npm fixture](https://github.com/uinaf/wax-canary-npm) with the shared archive and installation checks. Homebrew installs the original CLI artifact through a temporary formula on Linux.

An empty history must stop with `unresolved`. Once a release exists, the trial verifies its immutable release and signed source. Replaying the released commit must return `skip` without producing a version or notes. A missing release cannot authorize publication.

Every tag needs a release. The only exception is a version that the repository's own README on `main` calls skipped, in a line that starts with `Version X.Y.Z stopped halfway and was skipped.`

## Release verification

The [release workflow](.github/workflows/release.yml) tests Linux x64, Linux arm64 and macOS arm64. Pull requests use an unsigned test version. On a release push, a separate job signs and notarizes the Mac binary. A fresh Mac verifies the archive with Wax and `codesign`, rejects a different team and identifier, then runs the installed binary.

Keep the run ID, plan notes and collected archives. Compare each download with its build artifact and verify its provenance against the signed main commit. If publication is uncertain, inspect the tag, release and assets before taking any further action. Never replay an uncertain write.
