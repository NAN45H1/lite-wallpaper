pragma Singleton
import QtCore
import QtQuick
import Qt.labs.folderlistmodel
import com.hasib.litewallpaper 1.0
import org.kde.plasma.plasma5support as P5
import org.kde.kirigami as Kirigami
import "lib.js" as Lib

// How all widgets look, kept in ~/.config/litewidgets/look.ini. Every engine has its own copy of this, so each follows the file.
Item {
    id: root
    property int blur: 70           // 0 to 100
    property color tint: "#0c120e"
    property int shade: 34          // How much of the tint, 0 to 100
    property int corners: 26
    property bool edge: true
    property color inkSet: "#ffffff"
    property color accentSet: "#ffffff"        // Big letters and rings
    property color highlightSet: "#ffffff"     // The one thing that matters now: today, how far the song is
    property bool daisy: false              // Today is a daisy
    property string font: "Rubik"
    property bool shadow: false
    property string thickness: "bold"       // or "plain", "thin"
    // "Touch grass" at night: moonlight in place of its own white and yellow, but a colour chosen by hand stays
    property bool night: false
    readonly property bool moon: night && daisy
    property color ink: moon && Qt.colorEqual(inkSet, "#ffffff") ? "#e6efdf" : inkSet
    property color accent: moon && Qt.colorEqual(accentSet, "#ffffff") ? "#e6efdf" : accentSet
    property color highlight: moon && Qt.colorEqual(highlightSet, "#ffe14d") ? "#f2e08a" : highlightSet
    Behavior on ink { ColorAnimation { duration: 600 } }
    Behavior on accent { ColorAnimation { duration: 600 } }
    Behavior on highlight { ColorAnimation { duration: 600 } }
    // The touch-grass command notes day or night in a file. Plasma has no other way to read one.
    P5.DataSource { id: cat; engine: "executable"; onNewData: (name, data) => { disconnectSource(name); root.night = Lib.load(data.stdout, {}).active === "night"; } }
    FolderListModel {
        id: hour
        folder: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
        nameFilters: ["touch-grass.json"]
        showDirs: false
        property string seen: "?"
        // Other files in that folder change too
        function ask() { const now = count ? String(+get(0, "fileModified")) : ""; if (now === seen) return; seen = now; cat.connectSource("cat '" + String(hour.folder).replace("file://", "").replace(/'/g, "'\\''") + "/touch-grass.json' # " + Date.now()); }
        onDataChanged: ask()
        onModelReset: ask()
        onRowsInserted: ask()
        onRowsRemoved: ask()
    }
    readonly property var keys: ["blur", "tint", "shade", "corners", "edge", "ink", "accent", "highlight", "daisy", "font", "shadow", "thickness"]
    // A thin cut of a font, such as "Cascadia Code Light", ignores how bold the text should be, so its bolder cut is taken
    readonly property var cuts: { const all = Qt.fontFamilies(), full = font.replace(/ (Extra|Semi|Ultra|Demi)?(Thin|Light)$/i, ""), has = f => all.includes(f) ? f : ""; const plain = has(full) || has(font) || Qt.application.font.family; return { plain: plain, bold: has(full + " SemiBold") || plain, thin: has(full + " Light") || plain }; }
    readonly property string family: cuts.bold
    // The day name and other big letters
    readonly property string bigFamily: cuts[thickness]
    readonly property int bigWeight: ({ thin: Font.Light, plain: Font.Normal, bold: Font.DemiBold })[thickness]
    // Behind the letters: a dark shade of the wallpaper's own colour
    // shortcut: only the first screen's wallpaper counts, move this to Card.qml when there are two screens
    readonly property color halo: ink.hslLightness < 0.5 ? "#ffffff" : moon ? "#0f2417" : !picture ? "#18340a" : Lib.shade(colours.average.hslHue, colours.average.hslSaturation)
    readonly property string picture: still(Qt.application.screens[0]?.name ?? "")      // Kept, so that it is read again only when it is another one
    Kirigami.ImageColors { id: colours; source: root.picture }
    // Hardly anything behind the letters, so they need an edge
    readonly property bool outline: shadow || blur === 0 && shade < 40
    function on(c) { return c.hslLightness > 0.6 ? "#24331a" : "#ffffff"; }     // Words on a colour
    // Greens for shapes
    readonly property color moss: moon ? "#1d3027" : "#24331a"
    readonly property color leaf: moon ? "#86ad84" : "#a1bb57"
    
    readonly property color warning: ink.hslLightness < 0.5 ? "#c62828" : moon ? "#f0a08c" : "#ff9c8a"
    // "Touch grass": the colours of the grass, and buttercup for the one highlight. Text and rings stay white, because yellow disappears on bright grass.
    readonly property var presets: [
        ["Touch grass", { blur: 0, tint: "#ffffff", shade: 5, corners: 26, edge: false, ink: "#ffffff", accent: "#ffffff", highlight: "#ffe14d", daisy: true, shadow: true }],
        ["Glass", { blur: 70, tint: "#0c120e", shade: 34, corners: 26, edge: true, ink: "#ffffff", accent: "#ffffff", font: "Rubik", shadow: false, thickness: "bold" }],
        ["Light", { blur: 80, tint: "#ffffff", shade: 62, corners: 26, edge: true, ink: "#16181d", accent: "#16181d", font: "Rubik", shadow: false, thickness: "bold" }],
        ["Clear", { blur: 0, tint: "#000000", shade: 0, corners: 26, edge: false, ink: "#ffffff", accent: "#ffffff", font: "Rubik", shadow: true, thickness: "bold" }],
        ["Outline", { blur: 0, tint: "#000000", shade: 18, corners: 22, edge: true, ink: "#ffffff", accent: "#ffffff", font: "Space Grotesk", shadow: true, thickness: "bold" }],
        ["Dots", { blur: 0, tint: "#000000", shade: 92, corners: 30, edge: false, ink: "#ffffff", accent: "#e5262b", font: "Space Grotesk", shadow: false, thickness: "bold" }]
    ]
    function use(n) { const p = Object.assign({ daisy: false, highlight: presets[n][1].accent }, presets[n][1]); for (const k of Object.keys(p)) put(k, p[k]); }
    // Written only when asked: a Settings with properties of its own also writes when it loads, and then loses what is in the file
    function slot(key) { return key + "Set" in root ? key + "Set" : key; }
    function put(key, value) { root[slot(key)] = value; saved.setValue(key, typeof value === "object" ? String(value) : value); saved.sync(); }
    Settings { id: saved; location: folder.folder + "/look.ini" }
    function read() {
        saved.sync();
        for (const k of keys) {
            const v = saved.value(k), was = root[slot(k)];
            if (v === undefined) continue;
            const now = typeof was === "boolean" ? String(v) === "true" : typeof was === "number" ? Number(v) : typeof was === "string" ? String(v) : Qt.color(v);
            if (String(now) !== String(was)) root[slot(k)] = now;
        }
    }
    Component.onCompleted: read()
    FolderListModel {       // Tells when the file is written; install.sh makes the folder
        id: folder
        folder: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/litewidgets"
        nameFilters: ["look.ini"]
        onDataChanged: root.read()
        onModelReset: root.read()
        onRowsInserted: root.read()
    }
    LiteWallBridge { id: wallpaper }
    // Whether the wallpaper stands still, because windows cover it or the person wants it so
    function idle(screen) { wallpaper.reloadCount; const w = wallpaper.outputForScreen(screen); return !!w.active && !!(w.paused || w.released); }
    // How much Lite Wallpaper changes the picture, -1 to 1; the still does not have that in it
    function filter(screen) { wallpaper.reloadCount; const w = wallpaper.outputForScreen(screen), n = k => (Number(w[k]) || 0) / 100; return { brightness: n("brightness"), contrast: n("contrast"), saturation: n("saturation") }; }
    // The still picture of a screen's wallpaper; blurring the moving one would cost a lot
    function still(screen) {
        wallpaper.reloadCount;
        const w = wallpaper.outputForScreen(screen), p = !w.active ? "" : w.kind === "video" ? w.poster : w.path;
        return p ? "file://" + p.split("/").map(encodeURIComponent).join("/") : "";
    }
}
