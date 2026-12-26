import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// A square with the cover of the song, its name and the buttons on it
Card {
    id: card
    Player { id: music; onMoved: card.tick() }
    property real done: 0
    readonly property bool covered: cover.status === Image.Ready && music.track !== ""
    readonly property color ink: covered ? "white" : Look.ink
    function tick() { done = music.length > 0 ? Math.min(1, music.now() / music.length) : 0; }
    Timer { running: music.playing; repeat: true; interval: 1000; onTriggered: card.tick() }

    Kirigami.ShadowedImage {
        id: cover
        anchors.fill: parent
        visible: card.covered
        radius: card.corners
        color: "transparent"
        source: music.player?.artUrl ?? ""
        sourceSize: Qt.size(640, 640)
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {     // Keeps the words readable on a bright cover
        anchors.fill: parent
        visible: card.covered
        radius: card.corners
        gradient: Gradient {
            GradientStop { position: 0.25; color: "transparent" }
            GradientStop { position: 0.62; color: "#9924331a" }
            GradientStop { position: 1; color: "#e624331a" }
        }
        border { width: Look.edge ? 1 : 0; color: "#2effffff" }
    }
    Kirigami.Icon { visible: !card.covered; anchors.horizontalCenter: parent.horizontalCenter; y: 34; width: 64; height: 64; source: "media-album-cover-symbolic"; isMask: true; color: Look.ink; opacity: 0.55 }

    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18; bottomMargin: buttons.visible ? 10 : 18 }
        Ink { width: parent.width; elide: Text.ElideRight; text: music.track || "Nothing playing"; color: card.ink; font { pixelSize: 19; weight: Font.DemiBold } }
        Ink { width: parent.width; elide: Text.ElideRight; visible: text !== ""; text: music.artist; color: card.ink; opacity: 0.8; font.pixelSize: 14 }
        Item {
            id: bar
            visible: music.length > 0
            width: parent.width; height: 24
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: card.ink; opacity: 0.3 }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(4, parent.width * card.done); height: 4; radius: 2; color: card.covered && Look.highlight.hslLightness < 0.4 ? "white" : Look.highlight }
            TapHandler { enabled: !!music.player?.canSeek; onTapped: point => { music.player.position = point.position.x / bar.width * music.length * 1000; music.ask(); } }
        }
        Row {
            id: buttons
            visible: Plasmoid.configuration.buttons
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14
            Tap { anchors.verticalCenter: parent.verticalCenter; ink: card.ink; name: "media-skip-backward-symbolic"; text: "Previous song"; enabled: !!music.player?.canGoPrevious; onClicked: music.player.Previous() }
            Tap { size: 28; ink: card.ink; name: music.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; text: music.playing ? "Pause" : "Play"; enabled: !!music.player?.canControl; onClicked: music.player.PlayPause() }
            Tap { anchors.verticalCenter: parent.verticalCenter; ink: card.ink; name: "media-skip-forward-symbolic"; text: "Next song"; enabled: !!music.player?.canGoNext; onClicked: music.player.Next() }
        }
    }
}
