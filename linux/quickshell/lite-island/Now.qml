pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "lib.js" as Lib

// What every part of the island shares: settings, colours, music, sound, the timer, the shelf
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property alias cfg: cfg
    readonly property var modes: [["notch", "Notch"], ["island", "Dynamic"], ["split", "Twin"], ["orb", "Orb"], ["auto-reveal", "Edge"], ["full", "Menu Bar"]]
    readonly property var surfaces: [["moss", "Moss"], ["glass", "Glass"], ["adaptive", "Adaptive"], ["obsidian", "Obsidian"], ["clear", "Clear"], ["frame", "Frame"]]
    readonly property var mascots: [["eyes", "Eyes"], ["cat", "Cat"], ["pulse", "Pulse"], ["off", "Off"]]
    readonly property var glows: [["buttercup", "Buttercup", grass.highlight], ["auto", "Auto", "#7a8cff"], ["mono", "Mono", "#e6e6ea"], ["aurora", "Aurora", "#6e78ff"], ["cyan", "Cyan", "#38d9ff"], ["violet", "Violet", "#a86bff"], ["emerald", "Emerald", "#2ce69b"], ["amber", "Amber", "#ffb020"], ["rose", "Rose", "#ff55a3"]]
    FileView {
        path: Quickshell.env("LITE_ISLAND_CONFIG") || root.home + "/.config/lite-island.json"
        watchChanges: true
        printErrors: false
        blockLoading: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: cfg
            property bool on: true
            property string mode: "island"
            property string surface: "moss"
            property string mascot: "eyes"
            property string glow: "buttercup"
            property int opacity: 78        // Percent
            property int scale: 100         // Percent
            property int tall: 34           // Height when closed
            property string font: ""        // Else the one of the Lite widgets
            property bool music: true
            property bool onlyPlaying: true
            property bool brightness: true
            property bool volume: true
            property bool clock: true
            property bool battery: true
            property bool actions: true
            property bool shelf: true
            property bool focus: true
            property bool system: true
            property bool levels: false     // Also shows itself when the volume or brightness changes
            property bool minimal: false
            property bool hover: false      // Opens without a click
            property bool allScreens: false
            property bool hideFull: true
            property bool reserve: false    // Windows start below it
            property var goals: ["", "", ""]
            property var files: []          // On the shelf
        }
    }
    function run(command) { Quickshell.execDetached(command); }
    signal settings(string part)

    // The font of the Lite widgets, so that both look alike. A thin cut ignores how bold text should be.
    property string widgets: "Rubik"
    FileView { path: root.home + "/.config/litewidgets/look.ini"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: root.widgets = /^font=(.+)$/m.exec(text())?.[1] ?? "Rubik" }
    readonly property string family: { const all = Qt.fontFamilies(), want = cfg.font || widgets, full = want.replace(/ (Extra|Semi|Ultra|Demi)?(Thin|Light)$/i, ""); return [full + " SemiBold", full, want].find(f => all.includes(f)) ?? Application.font.family; }

    // Colours
    // "Touch grass": moss glass, and buttercup for the one highlight
    readonly property var daylight: ({ soil: "#1f2b17", glass: "#24331a", quiet: "#394826", picked: "#61773b", leaf: "#a1bb57", edge: "#c0d76c", text: "#f6f9ea", second: "#c3cfae", highlight: "#ffe14d", warning: "#ff9c8a", shadow: "#18340a" })
    readonly property var moonlight: ({ soil: "#18271f", glass: "#1d3027", quiet: "#2f4a3c", picked: "#4a6f57", leaf: "#86ad84", edge: "#a9cfa0", text: "#e6efdf", second: "#a9bba6", highlight: "#f2e08a", warning: "#f0a08c", shadow: "#0f2417" })
    readonly property var hues: night ? moonlight : daylight
    component Fade: ColorAnimation { duration: 600 }
    readonly property QtObject grass: QtObject {
        property color soil: root.hues.soil; Behavior on soil { Fade {} }
        property color glass: root.hues.glass; Behavior on glass { Fade {} }
        property color quiet: root.hues.quiet; Behavior on quiet { Fade {} }
        property color picked: root.hues.picked; Behavior on picked { Fade {} }
        property color leaf: root.hues.leaf; Behavior on leaf { Fade {} }
        property color edge: root.hues.edge; Behavior on edge { Fade {} }
        property color text: root.hues.text; Behavior on text { Fade {} }
        property color second: root.hues.second; Behavior on second { Fade {} }
        property color highlight: root.hues.highlight; Behavior on highlight { Fade {} }
        property color warning: root.hues.warning; Behavior on warning { Fade {} }
        property color shadow: root.hues.shadow; Behavior on shadow { Fade {} }
    }
    // The touch-grass command changes day and night for the whole desktop and notes it here
    property bool night: false
    property string when: "auto"            // or "day", "night"
    property bool switches: false           // The command is there
    readonly property string switcher: home + "/.local/bin/touch-grass"
    FileView { path: root.switcher; printErrors: false; onLoaded: root.switches = true }
    FileView {
        id: hour
        path: (Quickshell.env("XDG_CONFIG_HOME") || root.home + "/.config") + "/touch-grass.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { const s = JSON.parse(text()); root.night = s.active === "night"; root.when = s.mode ?? "auto"; } catch (e) { console.warn("touch-grass.json:", e.message); } }
        onLoadFailed: { root.night = false; root.when = "auto"; }
    }
    // The first time the file is not there yet, so it is looked for afterwards
    function turn(to) { when = to; change.exec([switcher, to]); }
    Process { id: change; onExited: hour.reload() }
    readonly property bool moss: cfg.surface === "moss"
    readonly property color glow: cfg.glow === "auto" ? strongest(song ? cover.colors : []) ?? strongest(walls.colors) ?? "#7a8cff" : glows.find(g => g[0] === cfg.glow)?.[2] ?? grass.highlight
    function strongest(all) {
        const of = c => c.hslSaturation * (1 - Math.abs(c.hslLightness - 0.5)), best = all.reduce((a, b) => !a || of(b) > of(a) ? b : a, null);
        return best && best.hslSaturation > 0.2 ? Qt.hsla(best.hslHue, Math.max(0.55, best.hslSaturation), Math.max(0.6, Math.min(best.hslLightness, 0.72)), 1) : null;
    }
    readonly property bool bright: walls.colors.length > 0 && walls.colors.reduce((n, c) => n + c.hslLightness, 0) / walls.colors.length > 0.6
    readonly property bool light: cfg.surface === "adaptive" && bright
    readonly property color ink: moss ? grass.text : light ? "#111318" : "#ffffff"
    readonly property color dim: moss ? grass.second : Qt.alpha(ink, 0.78)
    readonly property color well: moss ? grass.quiet : Qt.alpha(ink, 0.14)
    readonly property color under: light ? "#ffffff" : moss ? grass.glass : "#111318"     // Words and signs on ink or glow
    readonly property color warning: moss ? grass.warning : "#ff7a7a"
    readonly property color good: moss ? grass.leaf : "#2ce69b"
    // Whether the wallpaper shows through, the colour on top of it, and the rim
    readonly property var sheet: {
        const o = cfg.opacity / 100, c = Qt.color;
        switch (cfg.surface) {
        case "moss": return [false, Qt.alpha(grass.glass, 0.55 + 0.4 * o), Qt.alpha(grass.edge, night ? 0.24 : 0.28)];
        case "glass": return [true, Qt.alpha(c("#12141a"), 0.2 + 0.5 * o), Qt.rgba(1, 1, 1, 0.22)];
        case "adaptive": return [true, Qt.alpha(light ? c("#f6f8fc") : Lib.mix(c("#141720"), glow, 0.18), 0.3 + 0.55 * o), Qt.alpha(ink, 0.2)];
        case "clear": return [true, Qt.alpha(c("#000000"), 0.4 * o), Qt.rgba(1, 1, 1, 0.3)];
        case "frame": return [false, Qt.alpha(c("#0b0c10"), 0.6 + 0.35 * o), Qt.rgba(1, 1, 1, 0.85)];
        default: return [false, c("#000000"), Qt.rgba(1, 1, 1, 0.1)];
        }
    }

    // Lite Wallpaper notes what is on each screen, and a still picture of it when it moves
    property string picture: ""
    property bool frozen: false
    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/lite-wallpaper/wallpaper-state.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const all = JSON.parse(text()).outputs, on = all.find(o => o.primary) ?? all[0], file = on?.poster || (on?.kind === "image" ? on.path : "");
                root.picture = file ? "file://" + file.split("/").map(encodeURIComponent).join("/") : "";
            } catch (e) { console.warn("wallpaper-state.json:", e.message); }
        }
    }
    ColorQuantizer { id: walls; source: root.picture; depth: 3; rescaleSize: 32 }
    function freeze() { frozen = !frozen; run(["litewallpaper-runtime", frozen ? "--pause" : "--resume"]); }

    // Music: whoever plays; a paused player stays until another one starts
    property var player: null
    readonly property bool song: cfg.music && !!player?.trackTitle
    readonly property bool playing: song && player.isPlaying
    readonly property string art: song ? player.trackArtUrl ?? "" : ""
    function choose() { const all = Mpris.players.values; player = all.find(p => p.isPlaying) ?? (all.includes(player) ? player : all.find(p => p.trackTitle) ?? null); }
    Instantiator {
        model: Mpris.players
        delegate: Connections { required property var modelData; target: modelData; function onIsPlayingChanged() { root.choose(); } function onTrackTitleChanged() { root.choose(); } }
        onObjectAdded: Qt.callLater(root.choose)
        onObjectRemoved: Qt.callLater(root.choose)
    }
    // The cover as a file, because its colours cannot be read from the web. shortcut: two files, the system clears them at logout
    property string picked: ""
    ColorQuantizer { id: cover; source: root.picked; depth: 3; rescaleSize: 32 }
    onArtChanged: { if (/^https?:/.test(art)) Qt.callLater(fetch.next); else picked = art; }
    Process {
        id: fetch
        property string url: ""
        property int turn: 0
        function next() {
            if (running || !/^https?:/.test(root.art) || root.art === url) return;
            url = root.art; turn = 1 - turn;
            command = ["curl", "-sfL", "--proto", "=http,https", "--max-time", "10", "--max-filesize", "5000000", "-o", Quickshell.env("XDG_RUNTIME_DIR") + "/lite-island-cover-" + turn, "--", url];
            running = true;
        }
        onExited: code => { if (code === 0 && url === root.art) root.picked = "file://" + command[command.length - 3]; next(); }
    }

    // Sound and brightness
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sound: Pipewire.defaultAudioSink?.audio ?? null
    readonly property real loud: !sound || sound.muted ? 0 : sound.volume
    function setLoud(to) { if (sound) { sound.muted = false; sound.volume = Math.max(0, Math.min(1, to)); } }
    readonly property string soundIcon: "audio-volume-" + (loud <= 0 ? "muted" : loud < 0.34 ? "low" : loud < 0.67 ? "medium" : "high") + "-symbolic"
    property real bright01: -1      // 0 to 1, or -1 without a screen that can be dimmed
    property real most: 0
    readonly property var lamp: ["org.kde.ScreenBrightness", "/org/kde/ScreenBrightness/display0", "org.kde.ScreenBrightness.Display"]
    function askBright() { if (!ask.running) ask.running = true; }
    Process {
        id: ask
        command: ["busctl", "--user", "--json=short", "get-property"].concat(root.lamp, ["MaxBrightness", "Brightness"])
        stdout: StdioCollector { onStreamFinished: { try { const [m, b] = text.trim().split("\n").map(l => JSON.parse(l).data); if (m > 0) { root.most = m; root.bright01 = b / m; } } catch (e) {} } }
    }
    function setBright(to) { if (most) { bright01 = Math.max(0.01, Math.min(1, to)); send.start(); } }
    Timer { id: send; interval: 50; onTriggered: root.run(["busctl", "--user", "call"].concat(root.lamp, ["SetBrightness", "iu", String(Math.round(root.bright01 * root.most)), "0"])) }
    Process {
        running: cfg.on && cfg.levels
        command: ["busctl", "--user", "monitor", "--json=short", "--match=type='signal',path_namespace='/org/kde/ScreenBrightness'"]
        stdout: SplitParser { onRead: line => { try { const v = JSON.parse(line).payload.data[1].Brightness?.data; if (v !== undefined && root.most) { root.bright01 = v / root.most; root.level("brightness-high-symbolic", root.bright01); } } catch (e) {} } }
    }
    property var shown: null        // The level that just changed: { icon, value }
    function level(icon, value) { shown = { icon: icon, value: value }; fade.restart(); }
    Timer { id: fade; interval: 1600; onTriggered: root.shown = null }
    onLoudChanged: { if (cfg.levels && settled.done) level(soundIcon, loud); }
    onSoundChanged: { settled.done = false; settled.restart(); }
    Timer { id: settled; property bool done: false; interval: 700; running: true; onTriggered: done = true }

    // Battery
    readonly property var battery: cfg.battery && UPower.displayDevice?.isLaptopBattery ? UPower.displayDevice : null
    readonly property real charge: battery?.percentage ?? 1
    readonly property bool charging: !UPower.onBattery
    readonly property bool low: !!battery && !charging && charge < 0.2
    SystemClock { id: time; precision: SystemClock.Minutes }
    readonly property date date: time.date
    readonly property bool twelve: /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property string oclock: Qt.formatDateTime(date, twelve ? "h:mm" : "HH:mm")

    // The focus timer keeps the moment it ends, so it is right after a sleep too
    property bool resting: false    // It is a break
    property int worked: 25
    property bool over: false       // It just ended, until someone has looked
    property int length: 0          // Seconds
    property real left: 0
    property real ends: 0           // 0 while it is paused
    readonly property bool timing: left > 0
    function focus(minutes, rest) { resting = !!rest; if (!rest) worked = minutes; over = false; length = left = minutes * 60; ends = Date.now() + left * 1000; }
    function hold() { if (ends) { left = Math.max(1, (ends - Date.now()) / 1000); ends = 0; } else ends = Date.now() + left * 1000; }
    function stopFocus() { left = ends = 0; over = false; }
    readonly property var ending: resting ? ["The break is over.", "Back to it?"] : ["Time's up.", night && moss ? "Go dream of grass." : "Go touch grass."]
    Timer { interval: 1000; repeat: true; running: root.ends > 0; onTriggered: { root.left = Math.max(0, (root.ends - Date.now()) / 1000); if (!root.left) { root.ends = 0; root.over = true; root.run(["notify-send", "-a", "Dynamic Island", "-i", "chronometer", root.ending.join(" "), Math.round(root.length / 60) + " minutes done"]); } } }
    property var reached: []        // Goals done, until the next login

    // The shelf holds where files are, not the files
    function pin(urls) { const all = cfg.files.slice(); for (const u of urls) { const s = String(u); if (s.startsWith("file://") && !all.includes(s)) all.push(s); } cfg.files = all.slice(-12); }
    function unpin(url) { cfg.files = cfg.files.filter(f => f !== url); }

    // Processor, memory and heat, read only while someone looks
    property int looking: 0
    property real cpu: 0
    property real ram: 0
    property int heat: 0
    property var past: []
    property var was: null
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }
    FileView { id: hot; path: ""; blockLoading: true; printErrors: false }
    Process {
        running: root.looking > 0 && hot.path == ""
        command: ["sh", "-c", "for z in /sys/class/thermal/thermal_zone*; do case $(cat $z/type) in x86_pkg_temp|cpu*|k10temp) echo $z/temp; break;; esac; done"]
        stdout: StdioCollector { onStreamFinished: hot.path = text.trim() }
    }
    Timer {
        interval: 1500; repeat: true; running: root.looking > 0; triggeredOnStart: true
        onTriggered: {
            stat.reload(); mem.reload();
            const now = Lib.busy(stat.text());
            if (root.was && now[1] > root.was[1]) { root.cpu = (now[0] - root.was[0]) / (now[1] - root.was[1]); root.past = root.past.concat([root.cpu]).slice(-40); }
            root.was = now;
            root.ram = Lib.memory(mem.text());
            if (hot.path != "") { hot.reload(); root.heat = Math.round((Number(hot.text()) || 0) / 1000); }
        }
    }
}
