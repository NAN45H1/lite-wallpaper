// node test.cjs
const fs = require("fs"), a = require("assert");
const L = new Function(fs.readFileSync(__dirname + "/litewidgets/contents/ui/lib.js", "utf8").replace(/^\.pragma.*/, "") + ";return { lyrics, lineAt, closest, month, sky, skies, skyNames, dots, icon, shade, date, until, streak, week, key, mmss, quote, quotes, load, spoken, gone, sun, moon, moonName, town, bits, bytes, lasting, chip, drives, jobs, busiest, screen, song }")();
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
a.equal(L.shade(0.22, 0.33), "#18340a"); a.equal(L.shade(-1, 0), "#18340a"); a.match(L.shade(0.6, 0.4), /^#[0-9a-f]{6}$/); a.equal(L.shade(0.6, 0), "#1f1f1f");
a.equal(L.date("2027-02-30"), null); a.equal(L.date("soon"), null); a.equal(L.date("2027-6-3").getMonth(), 5);
const now = new Date(2026, 11, 26, 23, 50); a.equal(L.until(L.date("2026-12-27"), now), 1); a.equal(L.until(L.date("2026-12-26"), now), 0); a.equal(L.until(L.date("2026-12-20"), now), -6); a.equal(L.until(L.date("2027-06-30"), now), 186);
a.equal(L.key(now), "2026-12-26"); a.deepEqual(L.week(now).map(d => d.slice(8)), ["20", "21", "22", "23", "24", "25", "26"]);
a.equal(L.streak(["2026-12-24", "2026-12-25"], now), 2); a.equal(L.streak(["2026-12-24", "2026-12-26"], now), 1); a.equal(L.streak(["2026-12-24"], now), 0); a.equal(L.streak(undefined, now), 0);
a.deepEqual([0, 1, 59999, 60000, 1500000, 6000000].map(L.mmss), ["0:00", "0:01", "1:00", "1:00", "25:00", "100:00"]);
a.deepEqual(L.quotes("Well-made — Me\n\n Just words "), [["Well-made", "Me"], ["Just words", ""]]); for (let i = -3; i < 40; i++) a(L.quote(L.quotes(""), i)[1]);
a.deepEqual(L.load("nonsense", []), []); a.deepEqual(L.load('[{"text":"a"}]', []), [{ text: "a" }]);
a.deepEqual(L.spoken(16, 0), ["it is", "four", "o'clock"]); a.deepEqual(L.spoken(16, 26), ["it is twenty five", "past", "four"]); a.deepEqual(L.spoken(23, 45), ["it is a quarter", "to", "twelve"]); a.deepEqual(L.spoken(11, 58), ["it is", "twelve", "o'clock"]); a.deepEqual(L.spoken(4, 32), ["it is half", "past", "four"]); a.deepEqual(L.spoken(4, 33), ["it is twenty five", "to", "five"]);
a.deepEqual(L.gone(new Date(2026, 6, 1, 12)).map(x => x.toFixed(2)), ["0.50", "0.02", "0.50"]);
const at = (d, h, m) => a(Math.abs(d - Date.UTC(2026, d.getUTCMonth(), d.getUTCDate(), h, m)) < 6 * 6e4, d.toISOString()), hel = L.sun(new Date(2026, 11, 26), 60.17, 24.94), eq = L.sun(new Date(2026, 2, 20), 0, 0);
at(hel.rise, 7, 24); at(hel.set, 13, 17); at(eq.rise, 6, 4); at(eq.set, 18, 11); a.equal(L.sun(new Date(2026, 11, 26), 69.9, 27).always, "down"); a.equal(L.sun(new Date(2026, 5, 21), 69.9, 27).always, "up");
a.equal(L.moonName(L.moon(new Date(Date.UTC(2026, 11, 24, 1)))), "Full moon"); a.equal(L.moonName(L.moon(new Date(Date.UTC(2026, 7, 12, 17)))), "New moon");
a.equal(L.town("Asia/Ho_Chi_Minh"), "Ho Chi Minh"); a.deepEqual(L.bits(9), [true, false, false, true]);
a.deepEqual([0, 999, 1000, 1536, 59146436608, 443463528960].map(L.bytes), ["0 B", "999 B", "1.0 KB", "1.5 KB", "55 GB", "413 GB"]);
a.deepEqual([59, 4200, 180000].map(L.lasting), ["0 min", "1 h 10 min", "2 d 2 h"]); a.equal(L.chip("Intel(R) Core(TM) i5-1135G7 CPU @ 2.40GHz"), "Intel Core i5-1135G7");
a.deepEqual(L.drives("Filesystem 1B-blocks Used Avail Mounted on\n/dev/a2 400 100 300 /\n/dev/a1 300 1 299 /boot/efi\n/dev/a2 400 100 300 /home\n/dev/b 100 95 5 /media/me/My Stick\n"), [{ name: "System", free: 300, part: 0.25 }, { name: "My Stick", free: 5, part: 0.95 }]); a.deepEqual(L.drives(""), []);
const job = (id, name, work, start) => `${id} (${name}) S 1 1 1 0 -1 0 0 0 0 0 ${work} 0 0 0 20 0 1 0 ${start} 0 0`, one = L.jobs(["cpu  100 0 0 100 0 0 0 0 0 0", job(5, "a (b) c", 10, 7), job(6, "web", 50, 8), job(7, "web", 1, 9)].join("\n")), two = L.jobs(["cpu  200 0 0 200 0 0 0 0 0 0", job(5, "a (b) c", 30, 7), job(6, "web", 60, 8), job(7, "web", 11, 99)].join("\n"));
a.deepEqual(L.busiest(one, two, 5), [{ name: "web", part: 10.5 }, { name: "a (b) c", part: 10 }]);
a.equal(L.screen('{"outputs":[{"name":"X","currentModeId":"2","modes":[{"id":"2","size":{"width":1920,"height":1080},"refreshRate":59.96}]}]}', "X"), "1920 × 1080, 60 Hz"); a.equal(L.screen("", "X"), "");
a.equal(L.chip("Intel Corporation TigerLake-LP GT2 [Iris Xe Graphics] (rev 01)"), "Iris Xe Graphics"); a.equal(L.chip("11th Gen Intel(R) Core(TM) i5-1135G7 @ 2.40GHz"), "Intel Core i5-1135G7");
a.deepEqual(L.song('{"type":"a{sv}","data":{"xesam:title":{"type":"s","data":"T"},"xesam:artist":{"type":"as","data":["A","B"]},"mpris:length":{"type":"t","data":5}}}'), { track: "T", artist: "A, B", art: "", length: 5 }); a.equal(L.song("").track, "");
a.deepEqual(L.lyrics("[00:01]a\n[00:02]\n[00:03]♪\n[00:04]b\n[00:05]").map(l => l.words), ["a", "", "b", ""]);
console.log("ok");
