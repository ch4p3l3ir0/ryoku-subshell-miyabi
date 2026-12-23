// A bar without paper: on any wallpaper its ink stays readable, and a wallpaper
// that suits the ink already gets no shade.
import assert from "node:assert/strict";
import fs from "node:fs";
const src = fs.readFileSync(new URL("../qml/InkMath.js", import.meta.url), "utf8").replace(".pragma library", "").replace(/\nif \(typeof module[^\n]*\n?$/, "");
const M = new Function(src + "; return { onWallpaper, contrast };")();
let r = M.onWallpaper([5, 10, 8]);
assert.equal(r.ink, "#ffffff"); assert.deepEqual(r.veil, [0, 0, 0]);
r = M.onWallpaper([95, 90, 98]);
assert.equal(r.ink, "#141416"); assert.deepEqual(r.veil, [0, 0, 0]);
r = M.onWallpaper([19, 11, 10, 8, 14, 63, 65, 58]);
assert.equal(r.ink, "#ffffff"); assert.deepEqual(r.veil.slice(0, 5), [0, 0, 0, 0, 0]);
for (let i = 0; i < 300; ++i) {
  const levels = Array.from({ length: 8 }, (_, j) => (i * 37 + j * j * 13 * (i % 7)) % 101);
  r = M.onWallpaper(levels);
  assert.ok(M.contrast(r.ink, r.under) >= 5.8, JSON.stringify([levels, r]));
}
console.log("InkMath: all assertions passed");
