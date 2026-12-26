import QtQuick
import QtQuick.Effects
import QtQuick.Window
import com.hasib.litewallpaper 1.0
import "lib.js" as Lib

Card {
    id: card
    Player { id: music; onMoved: card.tick() }
    property real done: 0
    function tick() { done = music.length > 0 ? Math.min(1, music.now() / music.length) : 0; }
    Timer { running: music.playing; repeat: true; interval: 1000; onTriggered: card.tick() }

    // The record rests whenever the wallpaper does: behind windows and on battery
    LiteWallBridge { id: wallpaper }
    readonly property bool resting: { wallpaper.reloadCount; return !!wallpaper.outputForScreen(Screen.name).paused; }
    Timer { running: music.playing && !card.resting && card.visible; repeat: true; interval: 33; onTriggered: disc.rotation = (disc.rotation + 1.6) % 360 }

    Item {
        id: disc
        x: 20; anchors.verticalCenter: parent.verticalCenter
        width: 118; height: 118
        Rectangle { anchors.fill: parent; radius: width / 2; color: "#111114"; border { width: 1; color: "#40ffffff" } }
        Repeater { model: 4; Rectangle { required property int index; anchors.centerIn: parent; width: 108 - index * 10; height: width; radius: width / 2; color: "transparent"; border { width: 1; color: "#1fffffff" } } }
        Image { id: art; anchors.centerIn: parent; width: 62; height: 62; source: music.player?.artUrl ?? ""; sourceSize: Qt.size(124, 124); fillMode: Image.PreserveAspectCrop; asynchronous: true; visible: false }
        Item { id: round; anchors.fill: art; layer.enabled: true; visible: false; Rectangle { anchors.fill: parent; radius: width / 2 } }
        MultiEffect { anchors.fill: art; source: art; maskEnabled: true; maskSource: round; visible: art.status === Image.Ready }
        Rectangle { anchors.centerIn: parent; width: 62; height: 62; radius: 31; color: "#55555c"; visible: art.status !== Image.Ready }
        Rectangle { anchors.centerIn: parent; width: 9; height: 9; radius: 5; color: "#111114"; border { width: 1; color: "#80ffffff" } }
    }
    Rectangle {     // The arm, on the record while it plays
        x: 146; y: 26; width: 2; height: 74; radius: 1; color: "#d0ffffff"
        transformOrigin: Item.Top
        rotation: music.playing ? 16 : 0
        Behavior on rotation { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
        Rectangle { x: -4; y: -4; width: 10; height: 10; radius: 5; color: "white" }
    }

    Item {
        x: 168; y: 22; width: parent.width - x - 20; height: parent.height - 36
        Ink { id: title; width: parent.width; elide: Text.ElideRight; text: music.track || "Nothing playing"; font { family: Qt.application.font.family; pixelSize: 16; weight: Font.DemiBold } }
        Ink { id: by; y: 25; width: parent.width; elide: Text.ElideRight; text: music.artist; opacity: 0.75; font { family: Qt.application.font.family; pixelSize: 13 } }
        Item {
            y: 48; width: parent.width; height: 16
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; radius: 2; color: "#40ffffff" }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * card.done; height: 3; radius: 2; color: card.accent }
            TapHandler { enabled: !!music.player?.canSeek && music.length > 0; onTapped: point => { music.player.position = point.position.x / parent.width * music.length * 1000; music.ask(); } }
        }
        Ink { y: 64; text: Lib.time(card.done * music.length); font.pixelSize: 10; opacity: 0.7; visible: music.length > 0 }
        Ink { y: 64; anchors.right: parent.right; text: Lib.time(music.length); font.pixelSize: 10; opacity: 0.7; visible: music.length > 0 }
        Row {
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            spacing: 12
            Tap { name: "media-skip-backward-symbolic"; text: "Previous song"; enabled: !!music.player?.canGoPrevious; onClicked: music.player.Previous() }
            Tap { name: music.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; text: music.playing ? "Pause" : "Play"; enabled: !!music.player?.canControl; onClicked: music.player.PlayPause() }
            Tap { name: "media-skip-forward-symbolic"; text: "Next song"; enabled: !!music.player?.canGoNext; onClicked: music.player.Next() }
        }
    }
}
