// The clock's countdown: a plain timer with an optional note, or a pomodoro.
// Pure data with the time passed in, tested from tests/Countdown.test.mjs.

var MIN = 60000;
var FOCUS = 25, REST = 5, LONG_REST = 15, ROUNDS = 4;

function make(kind, minutes, round, note, now) {
    return { kind: kind, total: minutes * MIN, end: now + minutes * MIN, paused: 0, round: round, note: note };
}
function timer(minutes, note, now) {
    var m = Math.max(1, Math.min(24 * 60, Math.round(Number(minutes)) || 1));
    return make("timer", m, 0, String(note || "").trim().slice(0, 80), now);
}
function pomodoro(now) { return make("focus", FOCUS, 1, "", now); }

// What follows once `s` runs out: null at the end of a timer or of the last rest.
function next(s, now) {
    if (s.kind === "focus") return s.round >= ROUNDS ? make("long", LONG_REST, s.round, "", now) : make("rest", REST, s.round, "", now);
    if (s.kind === "rest") return make("focus", FOCUS, s.round + 1, "", now);
    return null;
}

function left(s, now) { return Math.max(0, s.paused > 0 ? s.paused : s.end - now); }
function due(s, now) { return !(s.paused > 0) && now >= s.end; }
// Ran out while nobody was looking (suspended, logged out): say so, do not chain.
function stale(s, now) { return due(s, now) && now - s.end > 2 * MIN; }

function copy(s) { return { kind: s.kind, total: s.total, end: s.end, paused: s.paused, round: s.round, note: s.note }; }
function toggle(s, now) {
    var o = copy(s);
    if (s.paused > 0) { o.end = now + s.paused; o.paused = 0; }
    else o.paused = Math.max(1, left(s, now));
    return o;
}
function add(s, minutes, now) {
    var o = copy(s), more = minutes * MIN;
    if (s.paused > 0) o.paused += more; else o.end = Math.max(now, s.end) + more;
    o.total = Math.max(o.total, left(o, now));
    return o;
}

function text(ms) {
    var s = Math.ceil(ms / 1000), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60;
    function two(n) { return n < 10 ? "0" + n : String(n); }
    return h > 0 ? h + ":" + two(m) + ":" + two(s % 60) : m + ":" + two(s % 60);
}

// The saved state back from disk, or null when it is not one.
function restore(raw) {
    var s;
    try { s = JSON.parse(String(raw)); } catch (e) { return null; }
    if (!s || ["timer", "focus", "rest", "long"].indexOf(s.kind) < 0) return null;
    if (!(s.total > 0) || !(s.end > 0)) return null;
    return { kind: s.kind, total: Number(s.total), end: Number(s.end), paused: Math.max(0, Number(s.paused) || 0),
             round: Math.max(0, Math.min(ROUNDS, Math.round(Number(s.round)) || 0)), note: String(s.note || "").slice(0, 80) };
}

if (typeof module !== "undefined" && module.exports)
    module.exports = { timer: timer, pomodoro: pomodoro, next: next, left: left, due: due, stale: stale, toggle: toggle, add: add, text: text, restore: restore, ROUNDS: ROUNDS };
