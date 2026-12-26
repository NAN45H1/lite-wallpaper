import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    readonly property var tasks: Lib.load(Plasmoid.configuration.tasks, [])
    readonly property int open: tasks.filter(t => !t.done).length
    function save(all) { Plasmoid.configuration.tasks = JSON.stringify(all); }
    Ink { x: 22; y: 18; text: "To do"; font { pixelSize: 21; weight: Font.DemiBold } }
    Ink { anchors { right: parent.right; rightMargin: 22 } y: 22; text: card.open ? card.open + " left" : card.tasks.length ? "All done" : ""; font { pixelSize: 16; weight: Font.DemiBold } }
    ListView {
        id: list
        anchors { fill: parent; topMargin: 54; bottomMargin: 54; leftMargin: 14; rightMargin: 14 }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: card.tasks
        delegate: Item {
            id: task
            required property int index
            required property var modelData
            readonly property bool over: hover.hovered
            width: ListView.view.width
            height: Math.max(36, words.implicitHeight + 12)
            HoverHandler { id: hover }
            TapHandler { onTapped: card.save(card.tasks.map((t, i) => i === task.index ? { text: t.text, done: !t.done } : t)) }
            Accessible.role: Accessible.CheckBox
            Accessible.name: modelData.text
            Accessible.checked: !!modelData.done
            Rectangle {
                x: 8; y: 8; width: 20; height: 20; radius: 6
                color: task.modelData.done ? Look.accent : "transparent"
                border { width: task.modelData.done ? 0 : 2; color: Look.ink }
                Kirigami.Icon { visible: !!task.modelData.done; anchors.centerIn: parent; width: 14; height: 14; source: "checkmark-symbolic"; isMask: true; color: Look.on(Look.accent) }
            }
            Ink { id: words; x: 38; y: 7; width: parent.width - 38 - 32; wrapMode: Text.Wrap; text: task.modelData.text; opacity: task.modelData.done ? 0.75 : 1; font { pixelSize: 17; weight: Font.DemiBold; strikeout: !!task.modelData.done } }
            Tap { anchors.right: parent.right; size: 14; visible: task.over; name: "window-close-symbolic"; text: "Delete"; onClicked: card.save(card.tasks.filter((t, i) => i !== task.index)) }
        }
    }
    Write {
        id: add
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 14; leftMargin: 22 }
        height: 30
        hint: "+  Add something"
        onAccepted: { const t = text.trim(); if (t) { card.save(card.tasks.concat([{ text: t, done: false }])); clear(); Qt.callLater(() => list.positionViewAtEnd()); } }
        onActiveFocusChanged: if (!activeFocus && text.trim()) accepted()
    }
}
