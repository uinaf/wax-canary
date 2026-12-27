# Wax CLI canary

This public fixture exercises [Wax](https://github.com/uinaf/wax/issues/40) with a small Blood executable.

Run `mise run verify` on Linux. The trial builds the binary, packages it, verifies its checksum and runs the extracted copy. It also checks that a changed archive fails verification.

The [workflow](.github/workflows/verify.yml) has read-only access. Its artifact is an unsigned rehearsal. Signing, notarization and installation from the [isolated tap](https://github.com/uinaf/homebrew-wax-canary) require separate evidence.

## Rehearse the published Wax binary

Run `gh workflow run verify.yml -R uinaf/wax-canary` and open the [run summary](https://github.com/uinaf/wax-canary/actions/workflows/verify.yml).

The [rehearsal](.github/workflows/rehearse.yml) verifies the pinned release, simulates main pushes against both public histories and runs Wax through the socket lab. It checks the [npm fixture](https://github.com/uinaf/wax-canary-npm) with the shared archive and installation checks. Homebrew installs the original CLI artifact through a temporary formula on Linux.

An empty history must stop with `unresolved`. Once a release exists, the trial verifies its immutable release and signed source. Replaying the released commit must return `skip` without producing a version or notes. A missing release cannot authorize publication.

## macOS qualification

The [signing trial](.github/workflows/sign.yml) builds and tests an unsigned arm64 executable on pull requests that change the trial. Only the first eligible push to `main` signs and notarizes the binary on Linux. A fresh Mac verifies the archive with Wax and `codesign`, rejects a different team and identifier, then runs the installed binary.

Keep the signed artifact and run ID. A rerun cannot sign again. Inspect the original job before starting another submission.

## First release recovery

The [first release](.github/workflows/release.yml) builds both archives from the signed push directly after [the reviewed parent](https://github.com/uinaf/wax-canary/commit/63ddbf458b1da4e8bd2bd02491c8a6f3e229db3a). That same commit must be the release target. Check the Linux and notarized Mac artifacts from that run against the manifest and the published assets.

Expect `inspect` to stop once after `record` succeeds. Check the six intent artifacts, release ID, tag, downloaded bytes and immutable release attestation. Then rerun only the failed `inspect` job. It must verify the same release without repeating any write. Stop if the writer failed or any evidence differs.

If a prerequisite fails before `record` starts, check the job history and remote inventories. A retry can only inspect. For a refused write, retain the status, GitHub request ID and error category. Require a separately reviewed change before scheduling a new writer.
