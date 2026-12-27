set -euo pipefail
cp "$RUNNER_TEMP/wax-preview" engine/wax
archive=$(sha256sum "$RUNNER_TEMP/wax-preview.tar.gz" | cut -d ' ' -f 1)
binary=$(sha256sum engine/wax | cut -d ' ' -f 1)
printf '* Wax archive: `%s`. Binary: `%s`.\n' "$archive" "$binary" >> "$GITHUB_STEP_SUMMARY"
printf '* Shared installer: `%s`. Socket lab: `%s`.\n' "$(git -C tools rev-parse HEAD)" "$(git -C engine rev-parse HEAD)" >> "$GITHUB_STEP_SUMMARY"
cd engine
unset GH_TOKEN GITHUB_TOKEN WAX_FIXTURES
mise run lab
printf '\nSocket simulation passed. No registry upload, signing, live recovery or tap publication attempted.\n' >> "$GITHUB_STEP_SUMMARY"
