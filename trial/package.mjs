import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { appendFileSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { digest, packageTarget, verifyArchive } from "../../tools/release/archive.ts";
import { smoke } from "../../tools/release/package.ts";

const repo = "uinaf/wax-canary-npm";
const name = "@uinaf/wax-canary-npm";
const target = packageTarget(repo);
assert.deepEqual(target, { name, directory: ".", workflow: ".github/workflows/release.yml" });
assert.notEqual(packageTarget("uinaf/wax-canary").name, name);
execFileSync("npm", ["test"], { cwd: "package", stdio: "inherit" });
const { version, integrity } = JSON.parse(readFileSync("package/dist/trial.json"));
const path = resolve(`package/dist/uinaf-wax-canary-npm-${version}.tgz`);
const hash = Buffer.from(integrity.slice("sha512-".length), "base64").toString("hex");
assert.equal(digest(path), hash);
const expected = { VERSION: version, DIGEST: hash };
const { exports, bin } = verifyArchive(path, name, expected);
const manifest = JSON.parse(execFileSync("tar", ["-xOzf", path, "package/package.json"]));
assert.equal(manifest.repository.url, `git+https://github.com/${repo}.git`);
assert.deepEqual(manifest.publishConfig, { access: "public", registry: "https://registry.npmjs.org/" });
const report = JSON.parse(execFileSync("npm", [
  "publish", "--dry-run", "--offline", "--ignore-scripts", "--access", "public", "--json", path,
]));
assert.deepEqual(Object.keys(report), [name]);
assert.equal(report[name].id, `${name}@${version}`);
assert.equal(report[name].integrity, integrity);
assert.throws(() => verifyArchive(path, "@uinaf/wax-canary", expected), /Unexpected archive package name/);
const consumer = mkdtempSync(join(tmpdir(), "wax-smoke-"));
try {
  const changed = join(consumer, "changed.tgz");
  writeFileSync(changed, Buffer.concat([readFileSync(path), Buffer.of(1)]));
  assert.throws(() => verifyArchive(changed, name, expected), /Artifact changed/);
  writeFileSync(join(consumer, "package.json"), '{"private":true}');
  execFileSync("npm", ["install", "--offline", "--ignore-scripts", "--no-audit", "--no-fund", path], { cwd: consumer });
  await smoke(consumer, name, exports, bin, version);
  appendFileSync(process.env.GITHUB_STEP_SUMMARY, `* Offline npm publish dry run and install: \`${name}@${version}\`, SHA-512 \`${hash}\`. Shared checks rejected changed bytes and the wrong name.\n`);
} finally {
  rmSync(consumer, { recursive: true, force: true });
}
