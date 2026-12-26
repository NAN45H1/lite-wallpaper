import QtQuick
import QtQuick.Controls.Basic as C
import Quickshell

// The settings window. Every change works at once and is kept in ~/.config/lite-island.json.
FloatingWindow {
    id: root
    title: "Dynamic Island"
    implicitWidth: 760; implicitHeight: 720
    minimumSize: Qt.size(620, 420)
    color: soil
    // The window follows the island: moss and buttercup, or black and white
    readonly property color soil: Now.moss ? Now.grass.soil : "#101114"
    readonly property color field: Now.moss ? Now.grass.quiet : "#23252b"
    readonly property color mark: Now.moss ? Now.grass.leaf : "white"
    readonly property color words: Now.moss ? Now.grass.text : "white"
    readonly property color under: Now.moss ? Now.grass.glass : "#111318"
    readonly property var cfg: Now.cfg
    component Say: Word { color: root.words }
    component Head: Say { width: parent.width; height: 34; verticalAlignment: Text.AlignBottom; bottomPadding: 6; font { pixelSize: 14; weight: Font.DemiBold } }
    component Pick: Press { property bool on; property string text; property string dot; name: text; width: Math.max(76, word.implicitWidth + (dot ? 46 : 28)); height: 36
        Rectangle { anchors.fill: parent; radius: 12; color: parent.on ? (Now.moss ? Now.grass.picked : "white") : root.field }
        Rectangle { visible: parent.dot !== ""; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; radius: 7; color: parent.dot || "white"; border { width: 1; color: "#40000000" } }
        Say { id: word; anchors.centerIn: parent; anchors.horizontalCenterOffset: parent.dot ? 9 : 0; text: parent.text; color: parent.on && !Now.moss ? root.under : root.words; font { pixelSize: 14; weight: parent.on ? Font.DemiBold : Font.Medium } } }
    component Choice: Flow { id: flow; property string key; property var options; width: parent.width; spacing: 6
        Repeater { model: flow.options; Pick { required property var modelData; text: modelData[1]; dot: modelData[2] ?? ""; on: root.cfg[flow.key] === modelData[0]; onClicked: root.cfg[flow.key] = modelData[0] } } }
    component Turn: Press { id: turn; property string key; property string text; readonly property bool on: root.cfg[key]; name: text; width: (parent.width - 8) / 2; height: 42; onClicked: root.cfg[key] = !on
        Accessible.role: Accessible.CheckBox; Accessible.checked: on
        Say { x: 6; width: parent.width - 66; anchors.verticalCenter: parent.verticalCenter; text: turn.text; font.pixelSize: 14 }
        Rectangle { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } width: 44; height: 25; radius: 13; color: turn.on ? root.mark : Now.moss ? Now.grass.quiet : "#3a3d45"
            Rectangle { x: turn.on ? 22 : 3; y: 3; width: 19; height: 19; radius: 10; color: turn.on ? root.under : root.words; Behavior on x { NumberAnimation { duration: 120 } } } } }
    component Range: Item { id: range; property string key; property string text; property string unit; property alias from: slide.from; property alias to: slide.to; width: parent.width; height: 40
        Say { anchors.verticalCenter: parent.verticalCenter; text: range.text; font.pixelSize: 14 }
        C.Slider { id: slide; x: 150; width: parent.width - 220; anchors.verticalCenter: parent.verticalCenter; stepSize: 1; value: root.cfg[range.key]; onMoved: root.cfg[range.key] = Math.round(value); Accessible.name: range.text
            background: Rectangle { x: slide.leftPadding; y: (slide.height - height) / 2; width: slide.availableWidth; height: 6; radius: 3; color: root.field; Rectangle { width: slide.visualPosition * parent.width; height: 6; radius: 3; color: root.mark } }
            handle: Rectangle { x: slide.leftPadding + slide.visualPosition * (slide.availableWidth - width); y: (slide.height - height) / 2; width: 18; height: 18; radius: 9; color: root.mark; border { width: 4; color: root.soil } } }
        Say { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: root.cfg[range.key] + range.unit; font.weight: Font.DemiBold } }

    function go(part) { if (part === "goals") Qt.callLater(() => page.contentY = Math.max(0, Math.min(goals.y, page.contentHeight - page.height))); }
    Flickable {
        id: page
        anchors { fill: parent; margins: 24; rightMargin: 14 }
        contentHeight: all.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        C.ScrollBar.vertical: C.ScrollBar {}
        Column {
            id: all
            width: parent.width - 14
            Turn { key: "on"; text: "Show the island"; width: parent.width }
            Head { text: "Shape" }
            Choice { key: "mode"; options: Now.modes }
            Head { text: "Surface" }
            Choice { key: "surface"; options: Now.surfaces }
            Head { text: "Face" }
            Choice { key: "mascot"; options: Now.mascots }
            Head { text: "Glow. Auto takes it from the song's cover or your wallpaper." ; font.weight: Font.Medium }
            Choice { key: "glow"; options: Now.glows }
            Head { text: "Size" }
            Choice { key: "scale"; options: [85, 100, 115, 130].map(n => [n, n + "%"]) }
            Head { text: "Font" }
            Choice { key: "font"; options: [["", "Same as the widgets"]].concat(["Rubik", "Inter", "Space Grotesk", "Noto Sans"].filter(f => f === "Rubik" || Qt.fontFamilies().includes(f)).map(f => [f, f])) }
            Item { width: 1; height: 12 }
            Range { key: "opacity"; text: "Opacity"; unit: "%"; from: 0; to: 100 }
            Range { key: "tall"; text: "Height, closed"; unit: ""; from: 32; to: 48 }
            Head { text: "What it shows" }
            Flow {
                width: parent.width; spacing: 8
                Turn { key: "music"; text: "Music" }
                Turn { key: "onlyPlaying"; text: "Music only while it plays" }
                Turn { key: "brightness"; text: "Brightness slider" }
                Turn { key: "volume"; text: "Volume slider" }
                Turn { key: "clock"; text: "Clock and date" }
                Turn { key: "battery"; text: "Battery" }
                Turn { key: "actions"; text: "Quick actions" }
                Turn { key: "shelf"; text: "Shelf for files" }
                Turn { key: "focus"; text: "Focus timer and goals" }
                Turn { key: "system"; text: "Processor, memory and heat" }
                Turn { key: "levels"; text: "Pop up on volume changes" }
                Turn { key: "minimal"; text: "Small when idle" }
            }
            Head { text: "How it behaves" }
            Flow {
                width: parent.width; spacing: 8
                Turn { key: "hover"; text: "Open without a click" }
                Turn { key: "reserve"; text: "Keep windows below it" }
                Turn { key: "hideFull"; text: "Hide behind full screen" }
                Turn { key: "allScreens"; text: "On every screen" }
            }
            Head { id: goals; text: "Goals for the focus page" }
            Column {
                width: parent.width; spacing: 6
                Repeater { model: 3
                    C.TextField { required property int index; width: parent.width; height: 38; text: root.cfg.goals[index] ?? ""; placeholderText: "Goal " + (index + 1); maximumLength: 60; color: root.words; placeholderTextColor: Now.moss ? Now.grass.second : "#8a8e98"; font { family: Now.family; pixelSize: 14 } leftPadding: 14
                        background: Rectangle { radius: 12; color: root.field; border { width: parent.activeFocus ? 1 : 0; color: root.mark } }
                        onEditingFinished: { const g = root.cfg.goals.slice(); while (g.length < 3) g.push(""); g[index] = text.trim(); root.cfg.goals = g; } } }
            }
            Item { width: 1; height: 20 }
        }
    }
}
