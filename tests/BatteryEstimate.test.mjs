import assert from "node:assert/strict";
import { createRequire } from "node:module";
const { decodeKey, hoursLeft } = createRequire(import.meta.url)("../qml/BatteryEstimate.js");
const hex = s => [...s].map(c => c.codePointAt(0).toString(16).toUpperCase().padStart(8, "0")).join("");
const file = rows => rows.map(([m, k, p, c = 0]) => [1.8e9 + m * 60, hex(k), p, c].join("\t")).join("\n") + "\n";
assert.equal(decodeKey(hex("xenta:FA60")), "xenta:FA60");
// 10 % in 2 h: 5 % an hour, so 40 % lasts 8 h
const steady = file([[0, "a", 50], [30, "a", 48], [60, "a", 45], [90, "a", 43], [120, "a", 40]]);
assert.equal(hoursLeft(steady, "a", 40), 8);
assert.equal(hoursLeft(steady, "b", 40), null);
// a night switched off is not use
assert.equal(hoursLeft(file([[0, "a", 50], [60, "a", 45], [600, "a", 45], [660, "a", 40]]), "a", 40), 8);
// only what came after the last charge counts
assert.equal(hoursLeft(file([[0, "a", 9], [30, "a", 20, 1], [60, "a", 60], [120, "a", 55], [180, "a", 50]]), "a", 50), 10);
// too little to say
assert.equal(hoursLeft(file([[0, "a", 30], [60, "a", 30]]), "a", 30), null);
assert.equal(hoursLeft(file([[0, "a", 30], [30, "a", 25, 1]]), "a", 25), null);
assert.equal(hoursLeft("", "a", 25), null);
console.log("BatteryEstimate: all assertions passed");
