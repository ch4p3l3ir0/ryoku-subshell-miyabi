// What the pings of network.py mean, in words. Pure, tested from
// tests/NetQuality.test.mjs. A sample is { n, lost, ms, jitter }.

var ENOUGH = 5;     // answers before a verdict
var LOST = 2;       // one lost packet alone says nothing

function silent(s) { return !!s && s.n >= ENOUGH && s.lost === s.n; }
function shaky(s, ms, jitter) { return s.lost >= LOST || s.ms > ms || s.jitter > jitter; }

// { level: wait|good|home|outside|down, text }
function verdict(router, internet, wifi) {
    if (!internet || internet.n < ENOUGH) return { level: "wait", text: "Measuring…" };
    // Some routers never answer a ping: then only the internet speaks.
    var home = !!router && router.n >= ENOUGH && !silent(router);
    if (silent(internet))
        return home ? { level: "down", text: "The router answers, the internet does not" }
                    : { level: "down", text: "No answer from the router or the internet" };
    if (home && shaky(router, wifi ? 40 : 10, wifi ? 25 : 8))
        return { level: "home", text: "Unstable at home, before the provider" };
    if (shaky(internet, 150, 30))
        return home ? { level: "outside", text: "Unstable outside, home is fine" }
                    : { level: "outside", text: "Unstable" };
    return { level: "good", text: "Steady, good for calls" };
}

function ms(v) { return v === null || v === undefined ? "–" : (v < 10 ? v.toFixed(1) : String(Math.round(v))) + " ms"; }
function loss(s) { return s && s.n > 0 ? Math.round(100 * s.lost / s.n) + "%" : "–"; }

// Bytes a second as providers sell it, in bits.
function rate(bytes) {
    if (bytes === undefined || bytes === null) return "–";
    var m = bytes * 8 / 1e6;
    if (m < 0.1) return Math.round(m * 1000) + " kb/s";
    return (m < 10 ? m.toFixed(1) : String(Math.round(m))) + " Mb/s";
}
function cable(mbit) { return mbit >= 1000 ? (mbit / 1000) + " Gb/s" : mbit + " Mb/s"; }

if (typeof module !== "undefined" && module.exports)
    module.exports = { verdict: verdict, ms: ms, loss: loss, rate: rate, cable: cable };
