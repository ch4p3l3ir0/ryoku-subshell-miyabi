// The season as one kanji, for the half of the world the desktop is set to.
var SEASONS = {
    spring: { glyph: "桜", name: "SPRING", image: "cherry blossom" },
    summer: { glyph: "蛍", name: "SUMMER", image: "firefly" },
    autumn: { glyph: "楓", name: "AUTUMN", image: "maple" },
    winter: { glyph: "雪", name: "WINTER", image: "Snow" }
};
var SOUTH = ["BR", "AR", "CL", "UY", "PY", "BO", "PE", "AU", "NZ", "ZA", "MZ", "AO", "NA", "BW", "ZW", "MG"];

// `locale` is a name such as "pt_BR". Turns on the usual equinox and solstice days.
function at(date, locale) {
    var south = SOUTH.indexOf(String(locale || "").split(/[_.-]/)[1]) >= 0;
    var d = (date.getMonth() + 1) * 100 + date.getDate();
    var north = d >= 1221 || d < 320 ? 0 : d < 621 ? 1 : d < 922 ? 2 : 3;
    return SEASONS[["winter", "spring", "summer", "autumn"][(north + (south ? 2 : 0)) % 4]];
}
if (typeof module !== "undefined" && module.exports) module.exports = { at: at, SEASONS: SEASONS };
