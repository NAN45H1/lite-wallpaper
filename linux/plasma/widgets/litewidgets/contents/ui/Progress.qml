import QtQuick
import org.kde.plasma.clock
import "lib.js" as Lib

Card {
    id: card
    Clock { id: clock }
    readonly property var parts: Lib.gone(clock.dateTime)
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        spacing: 12
        Repeater {
            model: ["Today", Qt.locale().toString(clock.dateTime, "MMMM"), String(clock.dateTime.getFullYear())]
            Item {
                required property int index
                required property string modelData
                width: parent.width; height: 36
                Ink { text: parent.modelData; font { pixelSize: 17; weight: Font.DemiBold } }
                Ink { anchors.right: parent.right; text: Math.floor(card.parts[parent.index] * 100) + "%"; font { pixelSize: 17; weight: Font.DemiBold; features: { "tnum": 1 } } }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 8; radius: 4; color: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
                    Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * card.parts[parent.parent.index]); color: Look.accent } }
            }
        }
    }
}
