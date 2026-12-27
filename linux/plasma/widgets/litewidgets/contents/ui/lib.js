.pragma library

// "[01:02.50]words" lines as [{ at: milliseconds, words }], in order
function lyrics(text) {
    const lines = [];
    for (const line of String(text || "").split("\n")) {
        const times = line.match(/\[\d+:\d+(?:\.\d+)?\]/g), words = line.replace(/\[[^\]]*\]/g, "").trim().replace(/^[♪\s]+$/, "");
        for (const t of times || []) { const [m, s] = t.slice(1, -1).split(":"); lines.push({ at: Math.round((m * 60 + Number(s)) * 1000), words }); }
    }
    // One break without words, however many lines it has
    return lines.sort((a, b) => a.at - b.at).filter((l, i, all) => l.words || !i || all[i - 1].words);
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
    "-": "0000 0000 0000 1111 0000 0000 0000", ":": "0 0 1 0 1 0 0", "°": "010 101 010 000 000 000 000"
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

// A dark shade of a wallpaper's colour, given its hue and saturation, 0 to 1; all greens share the one chosen for the grass
function shade(hue, saturation) {
    if (hue < 0 || hue > 0.17 && hue < 0.42) return "#18340a";
    const s = Math.min(0.68, saturation * 2), l = 0.12, f = n => { const k = (n + hue * 12) % 12; return Math.round(255 * (l - s * l * Math.max(-1, Math.min(k - 3, 9 - k, 1)))).toString(16).padStart(2, "0"); };
    return "#" + f(0) + f(8) + f(4);
}
function load(text, otherwise) { try { return JSON.parse(text) ?? otherwise; } catch (e) { return otherwise; } }

// "2027-06-30" as a day here, or null
function date(text) {
    const m = /^\s*(\d{4})-(\d\d?)-(\d\d?)\s*$/.exec(text || ""), d = m && new Date(m[1], m[2] - 1, m[3]);
    return d && d.getMonth() === m[2] - 1 && d.getDate() === Number(m[3]) ? d : null;
}
// Whole days from one day to another, whatever the clocks do in between
function until(day, now) { return Math.round((Date.UTC(day.getFullYear(), day.getMonth(), day.getDate()) - Date.UTC(now.getFullYear(), now.getMonth(), now.getDate())) / 864e5); }
function key(d) { return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0"); }
function before(d, days) { return new Date(d.getFullYear(), d.getMonth(), d.getDate() - days); }
function week(now) { return [6, 5, 4, 3, 2, 1, 0].map(n => key(before(now, n))); }
// Days in a row up to today; a day that is not over yet does not break it
function streak(days, now) {
    const has = n => (days || []).includes(key(before(now, n)));
    const first = has(0) ? 0 : 1;
    let n = first; while (has(n)) n++;
    return n - first;
}
function mmss(ms) { const s = Math.ceil(ms / 1000); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }

const sayings = [
    ["If I have seen further, it is by standing on the shoulders of giants.", "Isaac Newton"], ["Hope is the thing with feathers.", "Emily Dickinson"],
    ["We suffer more often in imagination than in reality.", "Seneca"], ["The unexamined life is not worth living.", "Socrates"],
    ["No man is an island.", "John Donne"], ["Brevity is the soul of wit.", "William Shakespeare"],
    ["All that we see or seem is but a dream within a dream.", "Edgar Allan Poe"], ["I think, therefore I am.", "René Descartes"],
    ["A journey of a thousand miles begins beneath your feet.", "Laozi"], ["The only thing we have to fear is fear itself.", "Franklin D. Roosevelt"]
];
// "Words — Who" lines as [words, who]; without any, the ones above
function quotes(text) {
    const own = String(text || "").split("\n").map(l => l.trim()).filter(l => l).map(l => { const i = l.lastIndexOf(" — "); return i < 0 ? [l, ""] : [l.slice(0, i).trim(), l.slice(i + 3).trim()]; });
    return own.length ? own : sayings;
}
function quote(all, n) { return all[(n % all.length + all.length) % all.length]; }

// "twenty five / past / four", to the nearest five minutes
function spoken(h, m) {
    const names = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"], five = Math.round(m / 5) % 12, hour = names[(h + (m > 32 ? 1 : 0)) % 12];
    if (five === 0) return ["it is", hour, "o'clock"];
    const part = ["", "five", "ten", "a quarter", "twenty", "twenty five", "half"][five > 6 ? 12 - five : five];
    return ["it is " + part, five > 6 ? "to" : "past", hour];
}
// How much of the day, month and year is over, 0 to 1
function gone(now) {
    const y = now.getFullYear(), m = now.getMonth(), of = (a, b) => (now - a) / (b - a);
    return [of(new Date(y, m, now.getDate()), new Date(y, m, now.getDate() + 1)), of(new Date(y, m, 1), new Date(y, m + 1, 1)), of(new Date(y, 0, 1), new Date(y + 1, 0, 1))];
}
// Sunrise and sunset of a day as dates, to a few minutes; or { always: "up" } or "down" near the poles
function sun(day, latitude, longitude) {
    const r = Math.PI / 180, noon = Date.UTC(day.getFullYear(), day.getMonth(), day.getDate(), 12), n = (noon - Date.UTC(day.getFullYear(), 0, 0, 12)) / 864e5, b = 2 * Math.PI * (n - 81) / 365;
    const tilt = -23.44 * Math.cos(2 * Math.PI * (n + 10) / 365.25) * r, late = 9.87 * Math.sin(2 * b) - 7.53 * Math.cos(b) - 1.5 * Math.sin(b);
    const half = (Math.sin(-0.833 * r) - Math.sin(latitude * r) * Math.sin(tilt)) / (Math.cos(latitude * r) * Math.cos(tilt));
    if (Math.abs(half) > 1) return { always: half > 1 ? "down" : "up" };
    const middle = noon - longitude * 240000 - late * 60000, w = Math.acos(half) / r * 240000;
    return { rise: new Date(middle - w), set: new Date(middle + w) };
}
// The age of the moon, 0 to 1: new, half, full, half, new
function moon(now) { const a = (now.getTime() / 864e5 - 10962.6) / 29.530588853; return a - Math.floor(a); }
function moonName(age) { return ["New moon", "Waxing crescent", "First quarter", "Waxing gibbous", "Full moon", "Waning gibbous", "Last quarter", "Waning crescent"][Math.round(age * 8) % 8]; }
// "Asia/Ho_Chi_Minh" as "Ho Chi Minh"
function town(zone) { return zone.split("/").pop().replace(/_/g, " "); }
// 4 binary digits, the largest first
function bits(n) { return [8, 4, 2, 1].map(b => (n & b) > 0); }

// 1536 as "1.5 KB"
function bytes(n) { let i = 0; while (n >= 999.5 && i < 4) { n /= 1024; i++; } return (i && n < 9.95 ? n.toFixed(1) : Math.round(n)) + " " + ["B", "KB", "MB", "GB", "TB"][i]; }
function lasting(seconds) { const m = Math.floor(seconds / 60), h = Math.floor(m / 60), d = Math.floor(h / 24); return d ? d + " d " + h % 24 + " h" : h ? h + " h " + m % 60 + " min" : m + " min"; }
// "11th Gen Intel(R) Core(TM) i5-1135G7 @ 2.40GHz" as "Intel Core i5-1135G7", and "Intel Corporation TigerLake-LP GT2 [Iris Xe Graphics] (rev 01)" as "Iris Xe Graphics"
function chip(name) { return String(name).replace(/^.*\[([^\]]+)\][^\]]*$/, "$1").replace(/^\d+\w+ Gen /, "").replace(/\((R|TM|C)\)/gi, "").replace(/\s*(CPU\s*)?@.*$/, "").replace(/\s+/g, " ").trim(); }
// What df says, without the small ones that only start the computer, and each drive once
function drives(text) {
    const seen = {};
    return String(text || "").split("\n").slice(1).map(l => /^(\S+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(.+)$/.exec(l)).filter(m => m && Number(m[2]) > 0 && !/^\/(boot|efi)(\/|$)/.test(m[5]) && !(m[1] in seen) && (seen[m[1]] = true))
        .map(m => ({ name: m[5] === "/" ? "System" : m[5].split("/").pop(), free: Number(m[4]), part: Number(m[3]) / (Number(m[3]) + Number(m[4]) || 1) }));
}
// /proc/stat and every /proc/<number>/stat: the work of the whole computer, and of each process by number and start
function jobs(text) {
    const lines = String(text || "").split("\n"), all = lines[0].trim().split(/\s+/).slice(1, 9).reduce((a, b) => a + Number(b), 0), each = {};
    for (const l of lines) { const m = /^(\d+) \((.*)\) (.+)$/.exec(l); if (!m) continue; const f = m[3].split(" "); each[m[1] + " " + f[19]] = { name: m[2], work: Number(f[11]) + Number(f[12]) }; }
    return { all, each };
}
// The programs that worked most between two of those, in percent of the whole processor
function busiest(from, to, count) {
    const sum = {}, whole = Math.max(1, to.all - from.all);
    for (const k in to.each) { const done = to.each[k].work - (from.each[k]?.work ?? 0); if (done > 0) sum[to.each[k].name] = (sum[to.each[k].name] ?? 0) + done; }
    return Object.keys(sum).map(name => ({ name, part: 100 * sum[name] / whole })).sort((a, b) => b.part - a.part).slice(0, count);
}
// "1920 × 1080, 60 Hz" of one screen from what kscreen-doctor -j says
function screen(text, name) {
    const o = (load(text, {}).outputs ?? []).find(o => o.name === name), m = o?.modes?.find(m => m.id === o.currentModeId);
    return m ? m.size.width + " × " + m.size.height + ", " + Math.round(m.refreshRate) + " Hz" : "";
}
// The song from what busctl says about a player's Metadata
function song(text) {
    const m = load(text, {}).data ?? {}, v = k => m[k]?.data;
    return { track: String(v("xesam:title") ?? ""), artist: [].concat(v("xesam:artist") ?? []).join(", "), art: String(v("mpris:artUrl") ?? ""), length: Number(v("mpris:length")) || 0 };
}
