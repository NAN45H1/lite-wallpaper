// node test.cjs
const fs = require("fs"), a = require("assert");
const L = new Function(fs.readFileSync(__dirname + "/litewidgets/contents/ui/lib.js", "utf8").replace(/^\.pragma.*/, "") + ";return { lyrics, lineAt, closest, month, sky, skies, skyNames, dots, icon }")();
const l = L.lyrics("[ar:x]\n[00:10.50]two\n[00:01.00][01:00]one\n[00:20.00]\nno time");
a.deepEqual(l, [{ at: 1000, words: "one" }, { at: 10500, words: "two" }, { at: 20000, words: "" }, { at: 60000, words: "one" }]);
a.deepEqual([0, 1000, 10499, 10500, 99999].map(t => L.lineAt(l, t)), [-1, 0, 0, 1, 3]); a.equal(L.lineAt([], 5), -1); a.deepEqual(L.lyrics(null), []);
a.equal(L.closest([{ duration: 200, syncedLyrics: "far" }, { duration: 182, syncedLyrics: "near" }, { duration: 180, syncedLyrics: null }], 180), "near"); a.equal(L.closest([], 1), "");
const d = L.month(2026, 11, 1); a.equal(d.length, 42); a.equal(d[0], 0); a.equal(d[1], 1); a.equal(d.indexOf(26) % 7, 5); a.equal(Math.max(...d), 31);   // December 2026 starts on a Tuesday
a.equal(L.month(2026, 1, 0)[0], 1); a.equal(L.month(2028, 1, 1).filter(x => x).length, 29);
for (let c = 0; c < 100; c++) a(L.skyNames[L.sky(c)] && L.skies[L.sky(c)]);
for (const s of Object.values(L.skies)) { const r = s.split(" "); a.equal(r.length, 9); a(r.every(x => x.length === 10)); }
for (const t of ["-20°", "7°", "98°", "1345678°"]) a.equal(new Set(L.dots(t).map(r => r.length)).size, 1);
for (const s in L.skies) if (s !== "night") a(L.icon(s, true) && L.icon(s, false));
console.log("ok");
