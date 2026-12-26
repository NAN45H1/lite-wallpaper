import QtQuick
import org.kde.kirigami as Kirigami
import Quickshell
import Quickshell.Wayland
import "lib.js" as Lib

// One screen. The window is a strip along the top that lets clicks through wherever nothing is shown.
PanelWindow {
    id: win
    required property var modelData
    readonly property var cfg: Now.cfg
    readonly property real k: cfg.scale / 100
    readonly property bool full: cfg.mode === "full"
    readonly property bool notch: cfg.mode === "notch"
    readonly property bool tucks: cfg.mode === "auto-reveal"
    property bool open: false
    property bool pinned: false
    property string page: "music"
    readonly property var pages: [["music", cfg.music], ["controls", cfg.brightness || cfg.volume || cfg.actions], ["shelf", cfg.shelf], ["focus", cfg.focus], ["system", cfg.system]].filter(p => p[1]).map(p => p[0])
    readonly property string face: open ? "open" : Now.shown ? "level" : Now.timing || Now.over ? "timer" : Now.song && (Now.playing || !cfg.onlyPlaying) ? "music" : "idle"
    readonly property bool hovered: over.hovered || drop.containsDrag
    readonly property var target: Lib.size(cfg.mode, face, cfg.tall, cfg.minimal)
    onOpenChanged: if (!open) Now.over = false
    function show(to) { if (Now.over && !to) to = "focus"; if (!pages.length) return Now.settings(""); page = pages.includes(to) ? to : Now.song && pages.includes("music") ? "music" : pages.includes(page) && page !== "music" ? page : pages.includes("controls") ? "controls" : pages[0]; open = true; Now.askBright(); }
    function close() { open = pinned = false; }
    function turn(by) { const i = pages.indexOf(page) + by; if (i >= 0 && i < pages.length) page = pages[i]; }
    function report() {
        const spots = [], walk = i => { if (!i.visible) return; if (i instanceof Press || i instanceof Level) { const p = i.mapToItem(null, i.width / 2, i.height / 2); spots.push([i.name, Math.round(p.x), Math.round(p.y)]); } for (const c of i.children) walk(c); };
        walk(stage);
        return { face: face, page: page, at: [main.x, main.y, main.width, main.height].map(Math.round), spots: spots };
    }
    onPagesChanged: if (open && !pages.includes(page)) { if (pages.length) page = pages[0]; else close(); }

    screen: modelData
    color: "transparent"
    anchors { left: true; right: true; top: true }
    implicitHeight: 300 * k
    WlrLayershell.namespace: "dock"     // KWin takes the kind of window from this name; anything else would count as an open window
    WlrLayershell.layer: cfg.hideFull ? WlrLayer.Top : WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusiveZone: full ? cfg.tall * k : cfg.reserve && !tucks ? (cfg.tall + (notch ? 0 : 12)) * k : 0
    mask: Region { item: hit; Region { item: win.full ? strip : null } }

    Item {
        id: stage
        width: win.width / win.k; height: win.height / win.k
        scale: win.k
        transformOrigin: Item.TopLeft
        // Here and not on the island, because what can be clicked would hide the pointer from it
        HoverHandler { id: over; onHoveredChanged: { if (hovered) { leave.stop(); if (win.cfg.hover && !win.open) dwell.restart(); } else { dwell.stop(); if (!win.pinned) leave.restart(); } } }
        WheelHandler { enabled: win.open; acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; property real sum: 0; onWheel: event => { sum += event.angleDelta.y + event.angleDelta.x; if (Math.abs(sum) >= 120) { win.turn(sum > 0 ? -1 : 1); sum = 0; } } }

        Item {      // The wallpaper, loaded tiny so that it is blurred when stretched
            id: back
            width: stage.width; height: stage.height
            visible: false
            layer.enabled: Now.sheet[0]
            layer.smooth: true
            Image { width: win.modelData.width / win.k; height: win.modelData.height / win.k; source: Now.sheet[0] ? Now.picture : ""; sourceSize.width: 48; asynchronous: true; smooth: true; fillMode: Image.PreserveAspectCrop }
        }

        Rectangle {     // Menu Bar
            id: strip
            visible: win.full
            width: stage.width; height: win.cfg.tall
            color: Now.sheet[0] ? "transparent" : Now.sheet[1]
            Image { anchors.fill: parent; visible: Now.sheet[0]; source: Now.sheet[0] && win.full ? Now.picture : ""; sourceSize.width: 48; fillMode: Image.PreserveAspectCrop; verticalAlignment: Image.AlignTop }
            Rectangle { anchors.fill: parent; visible: Now.sheet[0]; color: Now.sheet[1] }
            Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Now.sheet[2] }
            Press { anchors.fill: parent; plain: true; name: "Open the island"; onClicked: win.open ? win.close() : win.show("") }
            Row {
                x: 14; height: parent.height; spacing: 10
                Mascot { size: 16; anchors.verticalCenter: parent.verticalCenter }
                Word { visible: win.cfg.clock; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale().toString(Now.date, "dddd d MMMM") }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                height: parent.height; spacing: 9
                Bars { visible: Now.song; height: 13; anchors.verticalCenter: parent.verticalCenter }
                Word { anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 360); visible: Now.timing; text: Lib.clock(Now.left); font.weight: Font.DemiBold }
            }
            Row {
                anchors { right: parent.right; rightMargin: 14 }
                height: parent.height; spacing: 12
                Sign { anchors.verticalCenter: parent.verticalCenter; source: Now.soundIcon; visible: win.cfg.volume }
                Charge { anchors.verticalCenter: parent.verticalCenter }
                Word { visible: win.cfg.clock; anchors.verticalCenter: parent.verticalCenter; text: Now.oclock; font.weight: Font.DemiBold }
            }
        }

        Item {      // What takes the pointer; the edge of the screen too
            id: hit
            readonly property real all: main.width + (twin.width + 8) * main.apart
            x: win.full && !main.visible ? 0 : main.x - 6
            y: 0
            width: win.full && !main.visible ? 0 : all + 12
            height: win.tucks && !main.out ? 3 : Math.max(0, main.y + main.height + (win.open ? 8 : 2))
        }
        Item {
            x: hit.x; width: hit.width; height: win.tucks && !main.out ? 3 : hit.height
            DropArea {
                id: drop
                anchors.fill: parent
                enabled: win.cfg.shelf
                keys: ["text/uri-list"]
                onEntered: { leave.stop(); if (!win.open || win.page !== "shelf") win.show("shelf"); }
                onExited: if (!over.hovered) leave.restart()
                onDropped: event => { if (event.source) return; Now.pin(event.urls); event.accept(Qt.CopyAction); leave.restart(); }
            }
        }
        Timer { id: dwell; interval: 220; onTriggered: win.show("") }
        Timer { id: leave; interval: 700; onTriggered: { if (win.pinned || win.hovered) return; win.open = false; main.called = false; } }
        Connections { target: over; function onHoveredChanged() { if (over.hovered) main.called = true; } }

        component Ease: NumberAnimation { duration: Kirigami.Units.longDuration * (win.open ? 1 : 0.75); easing.type: Easing.OutCubic }
        Sheet {     // The other half of Twin
            id: twin
            x: main.x + main.width + 8 * main.apart - (1 - main.apart) * width
            y: main.y; width: Math.max(60, half.width + 28); height: main.height
            visible: main.apart > 0.02
            opacity: main.apart
            back: back
            lit: win.hovered
            Row { id: half; anchors.centerIn: parent; spacing: 9; opacity: main.apart
                Word { visible: win.cfg.clock && !win.cfg.minimal; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale().toString(Now.date, "ddd d") }
                Charge { anchors.verticalCenter: parent.verticalCenter } }
            Press { anchors.fill: parent; plain: true; name: "Open the island"; onClicked: win.show("") }
        }
        Sheet {
            id: main
            property bool called: false
            readonly property bool out: !win.tucks || called || win.open || win.face === "level"
            property real apart: win.cfg.mode === "split" && win.face === "idle" && half.width > 0 ? 1 : 0
            Behavior on apart { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            x: Math.round((stage.width - width - (twin.width + 8) * apart) / 2)
            y: win.full ? win.cfg.tall + 6 : !out ? -height - 12 : win.notch || win.tucks ? 0 : 8
            width: win.target[0] + (win.hovered && !win.open ? 8 : 0)
            height: win.target[1]
            ear: win.notch || win.tucks ? 9 : 0
            round: win.open ? 32 : win.notch || win.tucks ? 15 : height / 2
            visible: !win.full || win.open || win.face === "level"
            lit: win.open || win.hovered
            back: back
            Behavior on width { Ease {} }
            Behavior on height { Ease {} }
            Behavior on y { enabled: win.tucks; NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            Behavior on round { NumberAnimation { duration: 180 } }

            component Face: Item {
                property string of
                readonly property bool on: win.face === of
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: on ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: on ? 200 : 70 } }
            }
            Item {
                anchors.fill: parent
                clip: true
                Face {
                    of: "idle"
                    readonly property bool small: win.cfg.minimal || ["orb", "split"].includes(win.cfg.mode)
                    Mascot { id: pal; x: parent.small && !hour.visible ? (parent.width - width) / 2 : 13; anchors.verticalCenter: parent.verticalCenter; size: 18; awake: win.hovered }
                    Word { id: hour; visible: win.cfg.clock && !(win.cfg.mode === "orb" && win.cfg.minimal) && !(win.cfg.mode === "split" && win.cfg.minimal); x: parent.small ? parent.width - width - 14 : pal.x + (pal.visible ? pal.width + 10 : 2); anchors.verticalCenter: parent.verticalCenter; text: Now.oclock; font { pixelSize: 15; weight: Font.DemiBold } }
                    Row { visible: !parent.small; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                        Word { visible: win.cfg.clock; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale().toString(Now.date, "ddd d"); font.pixelSize: 14 }
                        Charge { anchors.verticalCenter: parent.verticalCenter } }
                }
                Face {
                    of: "music"
                    readonly property bool small: win.cfg.mode === "orb"
                    Cover { id: art; x: parent.small || win.notch || win.tucks ? 6 : 10; anchors.verticalCenter: parent.verticalCenter; width: parent.height - 12; radius: parent.small ? width / 2 : 7 }
                    Word { visible: win.cfg.clock && !parent.small && !win.cfg.minimal; anchors.centerIn: parent; text: Now.oclock; font { pixelSize: 15; weight: Font.DemiBold } }
                    Bars { id: bars; x: parent.width - 16 - width; anchors.verticalCenter: parent.verticalCenter }
                }
                Face {
                    of: "timer"
                    Dial { visible: !Now.over; x: 7; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; value: Now.length ? Now.left / Now.length : 0 }
                    Word { visible: !Now.over; x: 38; anchors.verticalCenter: parent.verticalCenter; text: Lib.clock(Now.left); font { pixelSize: 15; weight: Font.DemiBold; features: { "tnum": 1 } } }
                    Word { visible: win.cfg.mode !== "orb" && !Now.over; anchors { right: parent.right; rightMargin: 15; verticalCenter: parent.verticalCenter } text: Now.resting ? "Break" : Now.ends ? "Focus" : "Paused" }
                    Word { visible: Now.over; anchors.centerIn: parent; text: win.cfg.mode === "orb" ? "0:00" : Now.ending[1]; color: Now.glow; font { pixelSize: 14; weight: Font.DemiBold } }
                }
                Face {
                    of: "level"
                    id: popup
                    property var last: null
                    Connections { target: Now; function onShownChanged() { if (Now.shown) popup.last = Now.shown; } }
                    Level { x: 4; y: 4; width: parent.width - 8; height: parent.height - 8; icon: parent.last?.icon ?? ""; value: parent.last?.value ?? 0; enabled: false }
                }
                Loader {
                    active: win.open || opacity > 0.01
                    opacity: win.open ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: win.open ? 260 : 90 } }
                    width: 500; height: 212
                    x: (parent.width - width) / 2
                    sourceComponent: Panel { isle: win }
                }
            }
            Press { anchors.fill: parent; visible: !win.open; plain: true; name: "Open the island"; onClicked: win.show("") }
        }
    }
}
