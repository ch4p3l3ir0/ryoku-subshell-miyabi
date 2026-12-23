import assert from "node:assert/strict";
import { createRequire } from "node:module";
const S = createRequire(import.meta.url)("../qml/Season.js");
const g = (m, d, l) => S.at(new Date(2026, m - 1, d), l).name;
assert.deepEqual([g(12, 23, "pt_BR"), g(4, 10, "pt_BR"), g(7, 1, "pt_BR"), g(10, 1, "pt_BR")], ["SUMMER", "AUTUMN", "WINTER", "SPRING"]);
assert.deepEqual([g(12, 23, "ja_JP"), g(4, 10, "en_US"), g(7, 1, "pt_PT"), g(10, 1, "")], ["WINTER", "SPRING", "SUMMER", "AUTUMN"]);
assert.deepEqual([g(12, 20, "pt_BR"), g(12, 21, "pt_BR"), g(3, 19, "pt_BR"), g(3, 20, "pt_BR")], ["SPRING", "SUMMER", "SUMMER", "AUTUMN"]);
console.log("Season: all assertions passed");
