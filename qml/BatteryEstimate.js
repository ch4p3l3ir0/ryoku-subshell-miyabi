// Hours a wireless device has left, from BatteryHub's own history file
// (time, key, percent, charging; the key is written as UTF-32 in hex).
function decodeKey(hex) {
    var out = "";
    for (var i = 0; i + 8 <= hex.length; i += 8) out += String.fromCodePoint(parseInt(hex.slice(i, i + 8), 16));
    return out;
}

// Uses the discharge the device is in now, back to its last charge. Pauses of
// over an hour (switched off, PC asleep) do not count as use. Too little to go
// on (under 3 % or an hour of use) gives null, never a guess.
function hoursLeft(history, key, percent) {
    if (!key || !(percent > 0)) return null;
    var rows = [];
    var lines = String(history || "").split("\n");
    for (var i = 0; i < lines.length; ++i) {
        var f = lines[i].split("\t");
        if (f.length >= 4 && decodeKey(f[1]) === key) rows.push({ at: Number(f[0]), pct: Number(f[2]), charging: f[3].trim() !== "0" });
    }
    var last = rows.length - 1;
    if (last < 1 || rows[last].charging) return null;
    var used = 0, first = last;
    while (first > 0 && !rows[first - 1].charging && rows[first - 1].pct >= rows[first].pct) {
        var gap = rows[first].at - rows[first - 1].at;
        if (gap > 0 && gap <= 3600) used += gap;
        --first;
    }
    var drop = rows[first].pct - rows[last].pct;
    if (drop < 3 || used < 3600) return null;
    return percent / (drop / (used / 3600));
}
if (typeof module !== "undefined" && module.exports) module.exports = { decodeKey: decodeKey, hoursLeft: hoursLeft };
