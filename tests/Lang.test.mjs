// Every phrase the interface asks for has a Portuguese entry, and lane names,
// which are data, are never translated.
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";
const qml = new URL("../qml/", import.meta.url).pathname;
const { PT } = createRequire(import.meta.url)("../qml/Lang.js");
const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]);
const missing = new Set();
for (const f of walk(qml).filter(f => f.endsWith(".qml")))
  for (const m of fs.readFileSync(f, "utf8").matchAll(/L\.(?:t|own)\("((?:[^"\\]|\\.)*)"\)/g))
    if (!(m[1] in PT) && m[1] !== "MIYABI") missing.add(m[1]);
assert.deepEqual([...missing], []);
for (const f of ["BarSurface.qml", "RailSurface.qml"])
  assert.doesNotMatch(fs.readFileSync(qml + f, "utf8"), /effectiveLane\([^)]*L\.t/);
console.log("Lang: all assertions passed");
