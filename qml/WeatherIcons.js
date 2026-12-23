
// WMO weather code -> Material Symbols name, in step with the shell's
// services/lib/weather.js (symbolFor), which items cannot import.
function symbol(code, isDay) {
    var day = isDay !== false;
    if (code === undefined || code === null) return "cloud";
    if (code === 0) return day ? "clear_day" : "clear_night";
    if (code === 1 || code === 2) return day ? "partly_cloudy_day" : "partly_cloudy_night";
    if (code === 3) return "cloud";
    if (code === 45 || code === 48) return "foggy";
    if (code >= 95) return "thunderstorm";
    if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "weather_snowy";
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) return "rainy";
    return "cloud";
}

// The daemon sends numbers or ready strings ("24°C"); both become "24°".
function deg(v) {
    var n = Math.round(parseFloat(v));
    return isNaN(n) ? "–" : n + "°";
}

function wet(code) {
    return (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || code >= 95;
}
// The next rain in the hourly forecast (its first entry is the current hour):
// null when the next 12 hours are dry.
function rain(hourly) {
    var hours = hourly || [];
    for (var i = 0; i < hours.length && i < 12; ++i)
        if (wet(hours[i].code)) return { hours: i, time: String(hours[i].time || "").replace(/^0/, "") };
    return null;
}
if (typeof module !== "undefined" && module.exports) module.exports = { symbol: symbol, deg: deg, wet: wet, rain: rain };
