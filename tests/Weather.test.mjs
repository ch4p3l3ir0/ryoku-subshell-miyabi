import assert from "node:assert/strict";
import { createRequire } from "node:module";
const W = createRequire(import.meta.url)("../qml/WeatherIcons.js");
const day = codes => codes.map((code, i) => ({ code, time: String(i + 1).padStart(2, "0") + " PM" }));
assert.equal(W.rain(day([3, 3, 0, 45, 71])), null);           // cloud, fog and snow are not rain
assert.deepEqual(W.rain(day([3, 3, 61])), { hours: 2, time: "3 PM" });
assert.equal(W.rain(day([95, 3])).hours, 0);                    // a storm now
assert.equal(W.rain(day([...Array(12).fill(3), 61])), null);    // past 12 hours
assert.equal(W.rain(undefined), null);
assert.equal(W.deg("24°C"), "24°");
console.log("Weather: all assertions passed");
