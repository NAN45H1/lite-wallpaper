import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    readonly property string kind: Plasmoid.pluginName.split(".").pop()
    readonly property var size: ({ dayclock: [560, 190], calendar: [304, 272], weather: [310, 122], music: [356, 170], lyrics: [460, 190], rings: [356, 142] })[kind] ?? [300, 150]
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: root.size[0] * 0.5
        Layout.minimumHeight: root.size[1] * 0.5
        Layout.preferredWidth: root.size[0]
        Layout.preferredHeight: root.size[1]
        // Drawn at one size, then scaled to what the person dragged it to
        Loader {
            anchors.centerIn: parent
            width: root.size[0]
            height: root.size[1]
            scale: Math.min(parent.width / width, parent.height / height)
            source: ({ dayclock: "DayClock.qml", calendar: "MonthCard.qml", weather: "Weather.qml", music: "Vinyl.qml", lyrics: "Lyrics.qml", rings: "Rings.qml" })[root.kind] ?? ""
        }
    }
}
