import QtQuick
import org.kde.plasma.plasma5support as P5
import "lib.js" as Lib

Card {
    id: card
    property var drives: []
    P5.DataSource { engine: "executable"; interval: 60000; connectedSources: ["LC_ALL=C df -B1 --output=source,size,used,avail,target -x tmpfs -x devtmpfs -x efivarfs -x squashfs -x overlay 2>/dev/null"]; onNewData: (name, data) => card.drives = Lib.drives(data.stdout) }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        spacing: 12
        Repeater {
            model: card.drives.slice(0, 3)
            Item {
                id: drive
                required property var modelData
                readonly property bool full: modelData.part > 0.9
                width: parent.width; height: 36
                Ink { width: parent.width - free.width - 12; elide: Text.ElideRight; text: drive.modelData.name; font { pixelSize: 17; weight: Font.DemiBold } }
                Ink { id: free; anchors.right: parent.right; text: Lib.bytes(drive.modelData.free) + " free"; font { pixelSize: 16; weight: Font.DemiBold } }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 8; radius: 4; color: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
                    Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * drive.modelData.part); color: drive.full ? Look.warning : Look.accent } }
            }
        }
    }
}
