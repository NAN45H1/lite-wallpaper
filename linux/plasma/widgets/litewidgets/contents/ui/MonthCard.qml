import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    property int shift: 0       // Months from this one
    readonly property date today: clock.dateTime
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property int start: Plasmoid.configuration.weekStart >= 0 ? Plasmoid.configuration.weekStart : Qt.locale().firstDayOfWeek % 7
    Clock { id: clock }
    Ink {
        x: 24; y: 19
        text: Qt.locale().toString(card.first, card.first.getFullYear() === card.today.getFullYear() ? "MMMM" : "MMMM yyyy")
        font { pixelSize: 21; weight: Font.DemiBold }
        TapHandler { onTapped: card.shift = 0 }
    }
    Row {
        anchors { right: parent.right; rightMargin: 14 }
        y: 14
        Tap { letter: "‹"; size: 18; text: "Previous month"; onClicked: card.shift-- }
        Tap { letter: "›"; size: 18; text: "Next month"; onClicked: card.shift++ }
    }
    Item {
        anchors.fill: parent
        // Small numbers on a busy picture: a second halo
        layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} }
        Row {
            x: 17; y: 60
            Repeater {
                model: 7
                Ink { required property int index; width: 38; horizontalAlignment: Text.AlignHCenter; font { pixelSize: 14; weight: Font.DemiBold } text: Qt.locale().dayName((card.start + index) % 7, Locale.ShortFormat).charAt(0).toUpperCase() }
            }
        }
        Grid {
            x: 17; y: 84
            columns: 7
            Repeater {
                model: Lib.month(card.first.getFullYear(), card.first.getMonth(), card.start)
                Item {
                    required property int index
                    required property int modelData
                    readonly property bool now: card.shift === 0 && modelData === card.today.getDate()
                    width: 38; height: 33
                    Rectangle { anchors.centerIn: parent; width: 31; height: 31; radius: Math.min(15.5, Look.corners); color: Look.highlight; visible: parent.now && !Look.daisy }
                    Daisy { anchors.centerIn: parent; visible: parent.now && Look.daisy }
                    Ink {
                        anchors.centerIn: parent
                        visible: parent.modelData > 0
                        text: parent.modelData
                        color: !parent.now ? Look.ink : Look.on(Look.highlight)
                        styleColor: parent.now ? "transparent" : Qt.alpha(Look.halo, 0.85)
                        font { pixelSize: 17; weight: parent.now ? Font.Bold : Font.DemiBold }
                        opacity: !parent.now && [0, 6].includes((card.start + parent.index) % 7) ? 0.85 : 1
                    }
                }
            }
        }
    }
}
