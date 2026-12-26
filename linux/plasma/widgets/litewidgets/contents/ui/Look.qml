pragma Singleton
import QtCore
import QtQuick
import Qt.labs.folderlistmodel
import com.hasib.litewallpaper 1.0

// How all widgets look, kept in ~/.config/litewidgets/look.ini. Every engine has its own copy of this, so each follows the file.
Item {
    id: root
    property alias blur: saved.blur
    property alias tint: saved.tint
    property alias shade: saved.shade
    property alias corners: saved.corners
    property alias edge: saved.edge
    property alias ink: saved.ink
    property alias accent: saved.accent
    property alias font: saved.font
    property alias shadow: saved.shadow
    property alias thickness: saved.thickness
    // A thin cut of a font, such as "Cascadia Code Light", ignores how bold the text should be, so its bolder cut is taken
    readonly property var cuts: { const all = Qt.fontFamilies(), full = font.replace(/ (Extra|Semi|Ultra|Demi)?(Thin|Light)$/i, ""), has = f => all.includes(f) ? f : ""; const plain = has(full) || has(font) || Qt.application.font.family; return { plain: plain, bold: has(full + " SemiBold") || plain, thin: has(full + " Light") || plain }; }
    readonly property string family: cuts.bold
    // The day name and other big letters
    readonly property string bigFamily: cuts[thickness]
    readonly property int bigWeight: ({ thin: Font.Light, plain: Font.Normal, bold: Font.DemiBold })[thickness]
    readonly property color halo: ink.hslLightness > 0.5 ? "#18340a" : "#ffffff"
    readonly property var presets: [
        ["Glass", { blur: 70, tint: "#0c120e", shade: 34, corners: 26, edge: true, ink: "#ffffff", accent: "#ffffff", font: "Rubik", shadow: false, thickness: "bold" }],
        ["Light", { blur: 80, tint: "#ffffff", shade: 62, corners: 26, edge: true, ink: "#16181d", accent: "#16181d", font: "Rubik", shadow: false, thickness: "bold" }],
        ["Clear", { blur: 0, tint: "#000000", shade: 0, corners: 26, edge: false, ink: "#ffffff", accent: "#ffffff", font: "Rubik", shadow: true, thickness: "bold" }],
        ["Outline", { blur: 0, tint: "#000000", shade: 18, corners: 22, edge: true, ink: "#ffffff", accent: "#ffffff", font: "Space Grotesk", shadow: true, thickness: "bold" }],
        ["Dots", { blur: 0, tint: "#000000", shade: 92, corners: 30, edge: false, ink: "#ffffff", accent: "#e5262b", font: "Space Grotesk", shadow: false, thickness: "bold" }]
    ]
    function use(n) { const p = presets[n][1]; for (const k of Object.keys(p)) saved[k] = p[k]; }
    Settings {
        id: saved
        location: folder.folder + "/look.ini"
        property int blur: 70           // 0 to 100
        property color tint: "#0c120e"
        property int shade: 34          // How much of the tint, 0 to 100
        property int corners: 26
        property bool edge: true
        property color ink: "#ffffff"
        property color accent: "#ffffff"
        property string font: "Rubik"
        property bool shadow: false
        property string thickness: "bold"      // or "plain", "thin"
    }
    function read() {
        saved.sync();
        for (const k of Object.keys(presets[0][1])) {
            const v = saved.value(k, saved[k]), was = saved[k];
            const now = typeof was === "boolean" ? String(v) === "true" : typeof was === "number" ? Number(v) : typeof was === "string" ? String(v) : Qt.color(v);
            if (String(now) !== String(was)) saved[k] = now;
        }
    }
    FolderListModel {       // Tells when the file is written; install.sh makes the folder
        id: folder
        folder: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/litewidgets"
        nameFilters: ["look.ini"]
        onDataChanged: root.read()
        onModelReset: root.read()
        onRowsInserted: root.read()
    }
    LiteWallBridge { id: wallpaper }
    // How much Lite Wallpaper changes the picture, -1 to 1; the still does not have that in it
    function filter(screen) { wallpaper.reloadCount; const w = wallpaper.outputForScreen(screen), n = k => (Number(w[k]) || 0) / 100; return { brightness: n("brightness"), contrast: n("contrast"), saturation: n("saturation") }; }
    // The still picture of a screen's wallpaper; blurring the moving one would cost a lot
    function still(screen) {
        wallpaper.reloadCount;
        const w = wallpaper.outputForScreen(screen), p = !w.active ? "" : w.kind === "video" ? w.poster : w.path;
        return p ? "file://" + p.split("/").map(encodeURIComponent).join("/") : "";
    }
}
