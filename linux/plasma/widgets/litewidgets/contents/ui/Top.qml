import QtQuick
import QtQuick.Window
import org.kde.plasma.plasma5support as P5
import "lib.js" as Lib

// The programs that use the processor most
Card {
    id: card
    readonly property bool idle: Look.idle(Screen.name)
    property var last: null
    property var busy: []
    P5.DataSource {
        engine: "executable"; interval: 5000
        connectedSources: card.idle ? [] : ["cat /proc/stat /proc/[0-9]*/stat 2>/dev/null"]
        onNewData: (name, data) => { const now = Lib.jobs(data.stdout); if (card.last) card.busy = Lib.busiest(card.last, now, 5); card.last = now; }
    }
    Ink { anchors.centerIn: parent; visible: !card.busy.length; text: "Looking…"; font { pixelSize: 16; weight: Font.DemiBold } }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        Repeater {
            model: card.busy
            Item {
                required property var modelData
                width: parent.width; height: 30
                Ink { width: parent.width - 70; elide: Text.ElideRight; text: parent.modelData.name; font { pixelSize: 17; weight: Font.DemiBold } }
                Ink { anchors.right: parent.right; text: parent.modelData.part.toFixed(parent.modelData.part < 10 ? 1 : 0) + "%"; font { pixelSize: 17; weight: Font.DemiBold; features: { "tnum": 1 } } }
            }
        }
    }
}
