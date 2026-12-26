.pragma library

// "[01:02.50]words" lines as [{ at: milliseconds, words }], in order
function lyrics(text) {
    const lines = [];
    for (const line of String(text || "").split("\n")) {
        const times = line.match(/\[\d+:\d+(?:\.\d+)?\]/g), words = line.replace(/\[[^\]]*\]/g, "").trim();
        for (const t of times || []) { const [m, s] = t.slice(1, -1).split(":"); lines.push({ at: Math.round((m * 60 + Number(s)) * 1000), words }); }
    }
    return lines.sort((a, b) => a.at - b.at);
}
// The line being sung, or -1 before the first
function lineAt(lines, ms) { let i = -1; while (i + 1 < lines.length && lines[i + 1].at <= ms) i++; return i; }
// LRCLIB's search answer: the timed lyrics of the version closest in length, or "" when none is within 5 seconds
function closest(found, seconds) {
    const near = (found || []).filter(f => f.syncedLyrics && Math.abs(f.duration - seconds) <= 5).sort((a, b) => Math.abs(a.duration - seconds) - Math.abs(b.duration - seconds));
    return near.length ? near[0].syncedLyrics : "";
}
// The days of a month, with 0 for the empty places before the first; firstDay is 0 for Sunday
function month(year, m, firstDay) {
    const before = (new Date(year, m, 1).getDay() - firstDay + 7) % 7, count = new Date(year, m + 1, 0).getDate();
    return Array.from({ length: 42 }, (_, i) => i >= before && i < before + count ? i - before + 1 : 0);
}
function sky(code) {
    return code <= 1 ? "clear" : code === 2 ? "partly" : code === 45 || code === 48 ? "fog" : (code >= 51 && code <= 67) || (code >= 80 && code <= 82) ? "rain"
        : (code >= 71 && code <= 77) || code === 85 || code === 86 ? "snow" : code >= 95 ? "storm" : "cloudy";
}
const skyNames = { clear: "Clear", partly: "Partly cloudy", cloudy: "Cloudy", fog: "Fog", rain: "Rain", snow: "Snow", storm: "Storm" };

// The desktop theme's picture for a sky
function icon(sky, day) {
    return { clear: day ? "weather-clear" : "weather-clear-night", partly: day ? "weather-few-clouds" : "weather-few-clouds-night", cloudy: "weather-many-clouds", fog: "weather-fog", rain: "weather-showers", snow: "weather-snow", storm: "weather-storm" }[sky];
}

// Dot pictures: one string per row
const digits = {
    "0": "01110 10001 10001 10001 10001 10001 01110", "1": "00100 01100 00100 00100 00100 00100 01110",
    "2": "01110 10001 00001 00110 01000 10000 11111", "3": "01110 10001 00001 00110 00001 10001 01110",
    "4": "00010 00110 01010 10010 11111 00010 00010", "5": "11111 10000 11110 00001 00001 10001 01110",
    "6": "01110 10000 10000 11110 10001 10001 01110", "7": "11111 00001 00010 00100 01000 01000 01000",
    "8": "01110 10001 10001 01110 10001 10001 01110", "9": "01110 10001 10001 01111 00001 00001 01110",
    "-": "0000 0000 0000 1111 0000 0000 0000", "°": "010 101 010 000 000 000 000"
};
const skies = {
    clear: "0000100000 0100000100 0001110000 0011111000 1011111010 0011111000 0001110000 0100000100 0000100000",
    night: "0001110000 0011100000 0111000000 0111000000 0111000000 0111100010 0011111110 0001111100 0000000000",
    partly: "0000010000 0001000100 0000111000 0001111100 0011101100 0111110110 1111111100 1111111110 0111111100",
    cloudy: "0000000000 0000110000 0001111000 0111111100 1111111110 1111111111 1111111111 0111111110 0000000000",
    fog: "0000000000 0111111100 0000000000 1111111111 0000000000 0011111110 0000000000 1111111100 0000000000",
    rain: "0001110000 0111111100 1111111111 1111111111 0111111110 0000000000 0100100100 1001001000 0000000000",
    snow: "0001110000 0111111100 1111111111 1111111111 0111111110 0000000000 0100010001 0001000100 0100010001",
    storm: "0001110000 0111111100 1111111111 1111111111 0111111110 0000110000 0001100000 0000110000 0001000000"
};
// Rows of dots for a text such as "-20°"
function dots(text) {
    const rows = ["", "", "", "", "", "", ""];
    for (const c of text) digits[c].split(" ").forEach((r, i) => rows[i] += (rows[i] ? "0" : "") + r);
    return rows;
}
