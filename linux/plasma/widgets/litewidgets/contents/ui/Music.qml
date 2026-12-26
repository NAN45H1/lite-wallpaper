import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "lib.js" as Lib

// The cover of the song, its name and the buttons on the bare wallpaper, and grass that grows while it plays
Card {
    id: card
    bare: true
    twice: false      // The halos are on its parts
    Player { id: music; onMoved: card.tick() }
    readonly property bool idle: Look.idle(Screen.name)      // Screen is only known to items, not to the timer
    property real done: 0
    function tick() { done = music.length > 0 ? Math.min(1, music.now() / music.length) : 0; }
    Timer { running: music.playing; repeat: true; interval: card.idle ? 5000 : 250; onTriggered: card.tick() }       // The grass grows about a pixel in a second

    // With nothing to play it steps back after a moment, but stays to be moved while the desktop is edited
    opacity: music.track || away.running || Plasmoid.containment?.corona?.editMode ? 1 : 0
    enabled: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 400 } }
    Timer { id: away; interval: 5000; running: true }

    // Title, artist and cover come one after another; they change together, in a short fade
    property var shown: ({ track: "", artist: "", art: "" })
    readonly property string song: [music.track, music.artist, music.player?.artUrl ?? ""].join("\n")
    onSongChanged: { if (!music.track) away.restart(); change.restart(); }
    SequentialAnimation {
        id: change
        NumberAnimation { target: all; property: "opacity"; to: 0; duration: 100 }
        ScriptAction { script: card.shown = { track: music.track, artist: music.artist, art: String(music.player?.artUrl ?? "") } }
        NumberAnimation { target: all; property: "opacity"; to: 1; duration: 100 }
    }
    Item {
        id: all
        anchors { fill: parent; margins: 8 }
        Rectangle {
            width: 112; height: 112; radius: 18
            visible: cover.status !== Image.Ready
            color: Qt.alpha(Look.moss, 0.86)
            Kirigami.Icon { anchors.centerIn: parent; width: 48; height: 48; source: "emblem-music-symbolic"; isMask: true; color: Look.leaf }
        }
        Kirigami.ShadowedImage {
            id: cover
            width: 112; height: 112; radius: 18
            visible: status === Image.Ready
            color: "transparent"
            source: card.shown.art
            sourceSize: Qt.size(320, 320)
            fillMode: Image.PreserveAspectCrop
        }
        Column {
            layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} }        // A second halo, for the brightest grass
            anchors { left: cover.right; leftMargin: 8; right: parent.right; verticalCenter: cover.verticalCenter }
            Ink { id: title; x: 8; width: parent.width - 8; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; lineHeight: 23; lineHeightMode: Text.FixedHeight; text: card.shown.track || "Nothing playing"; font { pixelSize: 19; weight: Font.DemiBold } }
            Item { width: 1; height: 2 }
            Ink { x: 8; width: parent.width - 8; elide: Text.ElideRight; visible: text !== "" && (card.parent?.scale ?? 1) >= 0.75; text: card.shown.artist; font { pixelSize: 16; weight: Font.DemiBold } }
            Row {
                visible: Plasmoid.configuration.buttons
                x: 8 - (place - 20) / 2       // The first sign is in line with the words, and there is room for its circle
                layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} }
                readonly property int place: title.lineCount > 1 ? 32 : 36
                component Key: Tap { implicitWidth: parent.place; implicitHeight: parent.place }
                Key { name: "media-skip-backward-symbolic"; text: "Previous song"; enabled: !!music.player?.canGoPrevious; onClicked: music.player.Previous() }
                Key { name: music.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; text: music.playing ? "Pause" : "Play"; enabled: !!music.player?.canControl; onClicked: music.player.PlayPause() }
                Key { name: "media-skip-forward-symbolic"; text: "Next song"; enabled: !!music.player?.canGoNext; onClicked: music.player.Next() }
            }
        }
        Grass {
            id: bar
            y: 128; width: parent.width; height: 38
            visible: music.length > 0
            part: card.done
            Accessible.role: Accessible.ProgressBar
            Accessible.name: "How far the song is"
            HoverHandler { id: over; enabled: !!music.player?.canSeek; cursorShape: Qt.PointingHandCursor }
            TapHandler { enabled: !!music.player?.canSeek; onTapped: point => { music.player.position = point.position.x / bar.width * music.length * 1000; music.ask(); } }
            Ink { visible: over.hovered; x: Math.max(0, Math.min(bar.width - width, over.point.position.x - width / 2)); y: -14; text: Lib.mmss(over.point.position.x / bar.width * music.length); font { pixelSize: 14; weight: Font.DemiBold } }
        }
    }
}
