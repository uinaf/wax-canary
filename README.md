# Wax CLI canary

This public fixture exercises [Wax](https://github.com/uinaf/wax/issues/40) with a small Blood executable.

Run `mise run verify` on Linux. The trial builds the binary, packages it, verifies its checksum and runs the extracted copy. It also checks that a changed archive fails verification.

The [workflow](.github/workflows/verify.yml) has read-only access. Its artifact is an unsigned rehearsal. Signing, notarization and installation from the [isolated tap](https://github.com/uinaf/homebrew-wax-canary) require separate evidence.
