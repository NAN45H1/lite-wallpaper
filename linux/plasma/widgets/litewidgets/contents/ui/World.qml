import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    Clock { id: here }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        Repeater {
            model: Plasmoid.configuration.zones
            Item {
                id: place
                required property string modelData
                width: parent.width; height: 46
                Clock { id: there; timeZone: place.modelData }
                readonly property date time: there.dateTime     // KDE gives the time there as if it were a time here
                readonly property int ahead: Math.round((time - here.dateTime) / 900000) * 900      // Zones differ by quarters of an hour
                readonly property int days: Lib.until(time, here.dateTime)
                Ink { width: 170; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -9; text: Lib.town(place.modelData); font { pixelSize: 18; weight: Font.DemiBold } }
                Ink { anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 11; text: !there.valid ? "Not a time zone" : (place.days > 0 ? "Tomorrow, " : place.days < 0 ? "Yesterday, " : "") + (place.ahead === 0 ? "same time" : (place.ahead > 0 ? "+" : "−") + Math.abs(place.ahead / 3600) + " h"); font { pixelSize: 15; weight: Font.DemiBold } }
                Ink { visible: there.valid; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Qt.formatTime(place.time, Plasmoid.configuration.clock12 ? "h:mm ap" : "HH:mm"); color: Look.accent; font { pixelSize: 28; weight: Font.DemiBold; features: { "tnum": 1 } } }
            }
        }
    }
}
