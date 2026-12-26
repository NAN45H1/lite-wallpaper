import QtQuick
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    property int skipped: 0
    readonly property var all: Lib.quotes(Plasmoid.configuration.quotes)
    readonly property var now: Lib.quote(all, Lib.until(clock.dateTime, new Date(2026, 0, 1)) * -1 + skipped)
    Clock { id: clock }
    TapHandler { onTapped: card.skipped++ }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 26; verticalCenter: parent.verticalCenter }
        spacing: 8
        Ink { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; fontSizeMode: Text.Fit; minimumPixelSize: 16; text: card.now[0]; font { pixelSize: 22; weight: Font.DemiBold } }
        Ink { visible: text !== ""; width: parent.width; elide: Text.ElideRight; text: card.now[1]; font { pixelSize: 16; weight: Font.DemiBold } }
    }
}
