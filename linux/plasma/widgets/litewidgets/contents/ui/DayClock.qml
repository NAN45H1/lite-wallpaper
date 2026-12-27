import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid

Card {
    id: card
    bare: true
    twice: false      // Large letters
    readonly property string style: Plasmoid.configuration.clockStyle
    readonly property string hours: Qt.formatTime(clock.dateTime, Plasmoid.configuration.clock12 ? "h" : "HH")
    readonly property string time: hours + Qt.formatTime(clock.dateTime, ":mm")
    function day(f) { return Qt.locale().toString(clock.dateTime, f); }
    Clock { id: clock }
    Loader { anchors.fill: parent; active: ["pill", "flip", "dial", "dots", "words", "binary", "kanji"].includes(card.style); source: active ? "Face.qml" : ""; onLoaded: { item.card = card; } }
    Column {
        visible: card.style === "day"
        anchors.centerIn: parent
        spacing: 4
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.day("dddd"); color: Look.accent; font { family: Look.bigFamily; pixelSize: 88; weight: Look.bigWeight; letterSpacing: -2 } }
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.day("d MMMM") + "  ·  " + card.time; font { pixelSize: 28; weight: Font.DemiBold } }
    }
    Column {
        visible: card.style === "time"
        anchors.centerIn: parent
        spacing: -8
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.day("dddd, d MMMM"); font { pixelSize: 26; weight: Font.DemiBold } }
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.time; color: Look.accent; font { family: Look.bigFamily; pixelSize: 128; weight: Look.bigWeight; letterSpacing: -4; features: { "tnum": 1 } } }
    }
    Row {
        visible: card.style === "split"
        anchors.centerIn: parent
        spacing: 22
        Ink { text: card.hours; color: Look.accent; font { family: Look.bigFamily; pixelSize: 128; weight: Look.bigWeight; letterSpacing: -4 } }
        Rectangle { width: 3; height: 104; radius: 2; color: Look.ink; opacity: 0.4; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Ink { text: Qt.formatTime(clock.dateTime, "mm"); font { pixelSize: 72; weight: Font.Light } }
            Ink { text: card.day("ddd d MMM"); font { pixelSize: 22; weight: Font.Medium } }
        }
    }
    Column {
        visible: card.style === "serif"
        anchors.centerIn: parent
        spacing: 10
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.day("dddd").toUpperCase(); color: Look.accent; font { family: "Georgia"; pixelSize: 58; bold: true; letterSpacing: 9 } }
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.day("d MMMM yyyy") + "   " + card.time; font.pixelSize: 20 }
    }
}
