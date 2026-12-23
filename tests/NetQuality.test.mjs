import assert from "node:assert/strict";
import { createRequire } from "node:module";
const Q = createRequire(import.meta.url)("../qml/NetQuality.js");
const s = (ms, jitter = 0.5, lost = 0, n = 30) => ({ n, lost, ms, jitter });
const dead = { n: 10, lost: 10, ms: null, jitter: null };
const level = (...a) => Q.verdict(...a).level;

assert.equal(level(null, null), "wait");
assert.equal(level(s(0.4), s(12, 1, 0, 3)), "wait");
assert.equal(level(s(0.4), s(12)), "good");
assert.equal(level(s(0.4), s(12, 1, 1)), "good");      // one lost packet
assert.equal(level(s(0.4), s(12, 1, 3)), "outside");
assert.equal(level(s(0.4), s(12, 45)), "outside");
assert.equal(level(s(0.4, 0.1, 4), s(12, 1, 4)), "home");
assert.equal(level(s(20, 10), s(30), false), "home");
assert.equal(level(s(20, 10), s(30), true), "good");   // ordinary for Wi-Fi
assert.equal(level(s(0.4), dead), "down");
assert.match(Q.verdict(dead, dead).text, /router or/);
assert.equal(level(dead, s(12)), "good");              // a router that ignores ping
assert.equal(Q.ms(0.44), "0.4 ms"); assert.equal(Q.ms(11.9), "12 ms"); assert.equal(Q.ms(null), "–");
assert.equal(Q.loss(s(1, 1, 3)), "10%");
assert.equal(Q.rate(0), "0 kb/s"); assert.equal(Q.rate(1.25e6), "10 Mb/s"); assert.equal(Q.rate(625000), "5.0 Mb/s");
assert.equal(Q.cable(1000), "1 Gb/s"); assert.equal(Q.cable(2500), "2.5 Gb/s"); assert.equal(Q.cable(100), "100 Mb/s");
console.log("NetQuality: all assertions passed");
