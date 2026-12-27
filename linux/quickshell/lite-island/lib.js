// What can be worked out without a screen; test.cjs checks it

// Width and height of the closed island
function size(mode, state, tall, minimal) {
    const h = Math.max(32, Math.min(48, tall));
    if (state === "open") return [500, 212];
    if (state === "level") return [300, Math.max(38, h)];
    if (mode === "orb") return [state === "timer" ? 130 : state === "idle" && minimal ? h : 116, h];
    if (minimal) return [state === "timer" ? 230 : state === "music" ? 150 : mode === "split" ? h + 10 : 116, h];
    // As wide with music or a timer as without, so it does not jump
    return [mode === "split" && state === "idle" ? 130 : 268, h];
}
// The outline as an SVG path. `ear` is how far the top corners bend outwards, for a notch.
function outline(w, h, r, ear) {
    r = Math.max(0, Math.min(r, w / 2, ear ? h - ear : h / 2));
    const low = `A ${r} ${r} 0 0 1 ${w - r} ${h} L ${r} ${h} A ${r} ${r} 0 0 1 0 ${h - r}`;
    if (ear) return `M ${-ear} 0 L ${w + ear} 0 Q ${w} 0 ${w} ${ear} L ${w} ${h - r} ${low} L 0 ${ear} Q 0 0 ${-ear} 0 Z`;
    return `M ${r} 0 L ${w - r} 0 A ${r} ${r} 0 0 1 ${w} ${r} L ${w} ${h - r} ${low} L 0 ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
}
// 75 -> "1:15", 3700 -> "1:01:40"
function clock(seconds) {
    const s = Math.max(0, Math.floor(seconds)), two = n => String(n).padStart(2, "0"), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60;
    return (h ? h + ":" + two(m) : m) + ":" + two(s % 60);
}
// Busy and total time from /proc/stat
function busy(text) {
    const n = text.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number), all = n.reduce((a, b) => a + b, 0);
    return [all - n[3] - n[4], all];
}
// How full the memory is, 0 to 1, from /proc/meminfo
function memory(text) {
    const of = k => Number(new RegExp("^" + k + ":\\s+(\\d+)", "m").exec(text)?.[1] ?? 0);
    return of("MemTotal") ? 1 - of("MemAvailable") / of("MemTotal") : 0;
}
function mix(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1); }
if (typeof module !== "undefined") module.exports = { size, outline, clock, busy, memory };
