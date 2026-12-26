import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    // Each widget: file, width, height. It is drawn at that size, then scaled to what the person dragged it to.
    readonly property var kind: ({
        dayclock: ["DayClock.qml"].concat(({ pill: [340, 76], flip: [300, 160], dial: [220, 220], dots: [340, 120], words: [360, 210], binary: [230, 190], kanji: [230, 230] })[Plasmoid.configuration.clockStyle] ?? [520, 190]), calendar: ["MonthCard.qml", 300, 300], weather: ["Weather.qml", 330, Plasmoid.configuration.forecast ? 210 : 120],
        music: ["Music.qml", 320, 184], lyrics: ["Lyrics.qml", 460, 200], rings: ["Rings.qml", 24 + 108 * Math.max(1, Plasmoid.configuration.rings.length), 148],
        tasks: ["Tasks.qml", 290, 280], note: ["Note.qml", 280, 220], focus: ["Focus.qml", 270, 170], countdown: ["Countdown.qml", 270, 170],
        world: ["World.qml", 320, 30 + 46 * Math.max(1, Plasmoid.configuration.zones.length)], progress: ["Progress.qml", 320, 170], sun: ["Sun.qml", 330, 190],
        graph: ["Graph.qml", 320, 170], net: ["Net.qml", 320, 170], cores: ["Cores.qml", 320, 170], drives: ["Drives.qml", 320, 170],
        specs: ["Specs.qml", 400, 250], top: ["Top.qml", 320, 190], power: ["Power.qml", 320, 170],
        mixer: ["Mixer.qml", 340, 250], outputs: ["Outputs.qml", 340, 200], wave: ["Wave.qml", 420, 110], scape: ["Scape.qml", 340, 170],
        habits: ["Habits.qml", 380, 62 + 40 * Math.max(1, Plasmoid.configuration.habits.length)], quote: ["Quote.qml", 380, 150]
    })[Plasmoid.pluginName.split(".").pop()]
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: root.kind[1] * 0.5
        Layout.minimumHeight: root.kind[2] * 0.5
        Layout.preferredWidth: root.kind[1]
        Layout.preferredHeight: root.kind[2]
        Loader {
            anchors.centerIn: parent
            width: root.kind[1]
            height: root.kind[2]
            scale: Math.min(parent.width / width, parent.height / height)
            source: root.kind[0]
        }
    }
}
