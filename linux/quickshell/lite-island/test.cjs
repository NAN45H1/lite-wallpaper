const a = require("node:assert"), L = require("./lib.js");
a.equal(L.clock(75), "1:15"); a.equal(L.clock(3700), "1:01:40"); a.equal(L.clock(-3), "0:00");
a.deepEqual(L.busy("cpu  10 0 20 60 10 0 0 0 0 0\ncpu0 1"), [30, 100]);
a.equal(L.memory("MemTotal:  100 kB\nMemFree: 5 kB\nMemAvailable:  25 kB\n"), 0.75); a.equal(L.memory(""), 0);
for (const m of ["notch", "island", "split", "orb", "auto-reveal", "full"]) for (const s of ["idle", "music", "timer", "level", "open"]) for (const x of [true, false]) {
    const [w, h] = L.size(m, s, 34, x); a.ok(w >= h && h >= 32, m + s);
}
for (const ear of [0, 10]) a.ok(!/NaN|undefined/.test(L.outline(1, 34, 17, ear)));
console.log("ok");
