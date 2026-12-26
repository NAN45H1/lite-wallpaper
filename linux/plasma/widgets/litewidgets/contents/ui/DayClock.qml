import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid

Item {
    Clock { id: clock }
    Column {
        anchors.centerIn: parent
        spacing: 12
        Ink {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(clock.dateTime, "dddd").toUpperCase()
            color: Plasmoid.configuration.accent
            font { family: "Georgia"; pixelSize: 62; bold: true; letterSpacing: 9 }
        }
        Ink {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale().toString(clock.dateTime, "d MMMM yyyy").toUpperCase()
            opacity: 0.85
            font { pixelSize: 17; letterSpacing: 2 }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16
            Rectangle { width: 56; height: 1; color: "#66ffffff"; anchors.verticalCenter: parent.verticalCenter }
            Ink { text: Qt.formatTime(clock.dateTime, Plasmoid.configuration.clock12 ? "h:mm AP" : "HH:mm"); font { pixelSize: 24; weight: Font.Medium } }
            Rectangle { width: 56; height: 1; color: "#66ffffff"; anchors.verticalCenter: parent.verticalCenter }
        }
    }
}
