import QtQuick
import QtQuick.Templates as T
import org.kde.plasma.private.volume

// Where the sound comes out, and how loud
Card {
    id: card
    SinkModel { id: sinks }
    readonly property var sink: sinks.preferredSink
    PulseObjectFilterModel { id: real; filterOutInactiveDevices: true; sourceModel: sinks }
    Ink { anchors.centerIn: parent; visible: !rows.count; text: "No speakers found"; font { pixelSize: 16; weight: Font.DemiBold } }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        spacing: 4
        Slide { visible: rows.count > 0; width: parent.width; name: "Volume"; soft: card.halo; value: !card.sink || card.sink.muted ? 0 : card.sink.volume / PulseAudio.NormalVolume; onMoved: to => { if (!card.sink) return; card.sink.muted = false; card.sink.volume = Math.round(to * PulseAudio.NormalVolume); } }
        Repeater {
            id: rows
            model: real
            T.AbstractButton {
                id: one
                required property int index
                required property var model
                readonly property bool on: model.PulseObject === card.sink
                visible: index < 4
                width: parent.width; height: 34
                text: model.Description
                checkable: false
                onClicked: model.PulseObject.default = true
                Accessible.role: Accessible.RadioButton; Accessible.checked: on
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                background: Rectangle { x: -8; width: parent.width + 16; radius: 12; color: Look.ink; opacity: one.down ? 0.28 : one.hovered || one.visualFocus ? 0.16 : 0 }
                contentItem: Item {
                    Rectangle { id: dot; anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; radius: 7; color: one.on ? Look.highlight : "transparent"; border { width: one.on ? 0 : 2; color: Qt.alpha(Look.ink, 0.85) } }
                    Ink { anchors { left: dot.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter } elide: Text.ElideRight; text: one.text; font { pixelSize: 16; weight: Font.DemiBold } }
                }
            }
        }
    }
}
