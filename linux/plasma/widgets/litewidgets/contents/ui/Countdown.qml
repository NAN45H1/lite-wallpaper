import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    readonly property date today: clock.dateTime
    readonly property var chosen: Lib.date(Plasmoid.configuration.eventDate)
    // Until a day is chosen it counts to the New Year
    readonly property date day: chosen ?? new Date(today.getFullYear() + 1, 0, 1)
    readonly property int days: Lib.until(day, today)
    Clock { id: clock }
    Ink { x: 24; y: 20; width: parent.width - 48; elide: Text.ElideRight; text: Plasmoid.configuration.eventName || (card.chosen ? "My day" : "New Year"); font { pixelSize: 20; weight: Font.DemiBold } }
    Ink { id: number; x: 22; y: 42; text: card.days === 0 ? "Today" : Math.abs(card.days); color: Look.accent; font { family: Look.bigFamily; pixelSize: 68; weight: Look.bigWeight; letterSpacing: -2 } }
    Ink { visible: card.days !== 0; anchors { left: number.right; leftMargin: 12; baseline: number.baseline } text: (Math.abs(card.days) === 1 ? "day" : "days") + (card.days < 0 ? " ago" : ""); font { pixelSize: 22; weight: Font.DemiBold } }
    Ink { anchors { left: parent.left; leftMargin: 24; bottom: parent.bottom; bottomMargin: 18 } text: Qt.locale().toString(card.day, "dddd, d MMMM yyyy"); font { pixelSize: 16; weight: Font.DemiBold } }
}
