import assert from "node:assert/strict";
import { createRequire } from "node:module";
const C = createRequire(import.meta.url)("../qml/Countdown.js");
const T = 1_700_000_000_000, MIN = 60000;

let s = C.timer(25, "  tea ", T);
assert.equal(s.note, "tea");
assert.equal(C.text(C.left(s, T)), "25:00");
assert.equal(C.text(C.left(s, T + 1)), "25:00");
assert.equal(C.text(C.left(s, T + 1000)), "24:59");
assert.equal(C.due(s, T + 25 * MIN - 1), false);
assert.equal(C.due(s, T + 25 * MIN), true);
assert.equal(C.next(s, T), null);
assert.equal(C.timer("nonsense", null, T).total, MIN);
assert.equal(C.text(90 * MIN), "1:30:00");

// A pause holds the time left, however long it lasts.
let p = C.toggle(s, T + 5 * MIN);
assert.equal(C.left(p, T + 500 * MIN), 20 * MIN);
assert.equal(C.due(p, T + 500 * MIN), false);
p = C.toggle(p, T + 500 * MIN);
assert.equal(C.left(p, T + 501 * MIN), 19 * MIN);
assert.equal(C.left(C.add(s, 5, T), T), 30 * MIN);
assert.equal(C.add(s, 5, T).total, 30 * MIN);

// Four focuses, three short rests, one long rest, and it ends.
let q = C.pomodoro(T); const seen = [];
while (q) { seen.push(q.kind + q.round); q = C.next(q, T); }
assert.deepEqual(seen, ["focus1", "rest1", "focus2", "rest2", "focus3", "rest3", "focus4", "long4"]);

assert.equal(C.stale(s, T + 26 * MIN), false);
assert.equal(C.stale(s, T + 28 * MIN), true);
assert.deepEqual(C.restore(JSON.stringify(s)), s);
for (const bad of ["", "{}", "null", '{"kind":"x","total":1,"end":1}', '{"kind":"timer","total":0,"end":1}']) assert.equal(C.restore(bad), null);
console.log("Countdown: all assertions passed");
