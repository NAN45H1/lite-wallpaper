import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.volume

// How loud each program is
Card {
    id: card
    PulseObjectFilterModel { id: apps; filters: [{ role: "VirtualStream", value: false }]; sourceModel: SinkInputModel {} }
    Ink { anchors.centerIn: parent; visible: !rows.count; text: "No program plays sound"; font { pixelSize: 16; weight: Font.DemiBold } }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        spacing: 6
        Repeater {
            id: rows
            model: apps
            Item {
                id: app
                required property int index
                required property var model
                readonly property var stream: model.PulseObject
                readonly property string name: model.Client?.properties?.["application.name"] ?? model.Client?.name ?? model.Name ?? ""
                visible: index < 4
                width: parent.width; height: 48
                Kirigami.Icon { id: sign; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; source: app.model.IconName || "audio-volume-high"; fallback: "audio-volume-high"; opacity: app.model.Muted ? 0.4 : 1
                    TapHandler { onTapped: app.stream.muted = !app.stream.muted }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    Accessible.role: Accessible.Button; Accessible.name: (app.model.Muted ? "Unmute " : "Mute ") + app.name }
                Ink { anchors { left: sign.right; leftMargin: 14; right: much.left; rightMargin: 8 } elide: Text.ElideRight; text: app.name; font { pixelSize: 16; weight: Font.DemiBold } }
                Ink { id: much; anchors.right: parent.right; text: app.model.Muted ? "Muted" : Math.round(slide.value * 100) + "%"; font { pixelSize: 15; weight: Font.DemiBold; features: { "tnum": 1 } } }
                Slide { id: slide; anchors { left: sign.right; leftMargin: 14; right: parent.right; bottom: parent.bottom; bottomMargin: -4 } name: app.name; soft: card.halo; value: app.model.Volume / PulseAudio.NormalVolume; onMoved: to => { app.stream.muted = false; app.stream.volume = Math.round(to * PulseAudio.NormalVolume); } }
            }
        }
    }
}
