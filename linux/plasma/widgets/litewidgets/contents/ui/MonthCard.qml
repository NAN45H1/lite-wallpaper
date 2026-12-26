import QtQuick
import org.kde.plasma.clock
import "lib.js" as Lib

Card {
    id: card
    property int shift: 0       // Months from this one
    readonly property date today: clock.dateTime
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property int start: Qt.locale().firstDayOfWeek % 7
    Clock { id: clock }
    Tap { x: 14; y: 10; name: "go-previous-symbolic"; text: "Previous month"; onClicked: card.shift-- }
    Tap { x: parent.width - width - 14; y: 10; name: "go-next-symbolic"; text: "Next month"; onClicked: card.shift++ }
    Ink {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 18
        text: Qt.locale().toString(card.first, "MMMM yyyy").toUpperCase()
        font { pixelSize: 14; weight: Font.Medium; letterSpacing: 1 }
        TapHandler { onTapped: card.shift = 0 }
    }
    Row {
        x: 19; y: 52
        Repeater {
            model: 7
            Ink { required property int index; width: 38; horizontalAlignment: Text.AlignHCenter; opacity: 0.6; font.pixelSize: 11; text: Qt.locale().dayName((card.start + index) % 7, Locale.ShortFormat).charAt(0).toUpperCase() }
        }
    }
    Rectangle { x: 16; y: 74; width: parent.width - 32; height: 1; color: "#26ffffff" }
    Grid {
        x: 19; y: 80
        columns: 7
        Repeater {
            model: Lib.month(card.first.getFullYear(), card.first.getMonth(), card.start)
            Item {
                required property int index
                required property int modelData
                readonly property bool now: card.shift === 0 && modelData === card.today.getDate()
                width: 38; height: 30
                Rectangle { anchors.centerIn: parent; width: 27; height: 27; radius: 14; color: card.accent; visible: parent.now }
                Ink {
                    anchors.centerIn: parent
                    visible: parent.modelData > 0
                    text: parent.modelData
                    color: parent.now ? (card.accent.hslLightness > 0.55 ? "#111" : "white") : "white"
                    style: parent.now ? Text.Normal : Text.Raised
                    opacity: !parent.now && [0, 6].includes((card.start + parent.index) % 7) ? 0.7 : 1
                }
            }
        }
    }
}
