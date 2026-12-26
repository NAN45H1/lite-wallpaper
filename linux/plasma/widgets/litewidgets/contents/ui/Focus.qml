import QtQuick
import org.kde.notification
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    // Kept in the settings, so it goes on after a restart: resting, ends (when it runs) or left (when it is paused)
    readonly property var kept: Lib.load(Plasmoid.configuration.focusState || "{}", {})
    readonly property bool resting: !!kept.resting
    readonly property bool running: kept.ends > 0
    readonly property real whole: 60000 * (resting ? Plasmoid.configuration.breakMinutes : Plasmoid.configuration.focusMinutes)
    property real now: Date.now()
    readonly property real remains: running ? Math.max(0, kept.ends - now) : kept.left ?? whole
    function set(s) { now = Date.now(); Plasmoid.configuration.focusState = JSON.stringify(s); }
    function toggle() { if (running) set({ resting: resting, left: remains }); else set({ resting: resting, ends: Date.now() + remains }); }
    Timer {
        interval: 1000; repeat: true; running: card.running; triggeredOnStart: true
        onTriggered: {
            card.now = Date.now();
            if (card.remains > 0) return;
            const late = card.now - card.kept.ends > 60000, rested = card.resting;       // Ended while the laptop was off: no notice, no break
            if (!late) { done.title = rested ? "The break is over" : Look.moon ? "Time's up. Go dream of grass." : "Time's up. Go touch grass."; done.text = rested ? "Start the next round when you are ready." : Plasmoid.configuration.breakMinutes + " minutes of break, starting now."; done.sendEvent(); }
            card.set(rested || late ? {} : { resting: true, ends: Date.now() + 60000 * Plasmoid.configuration.breakMinutes });
        }
    }
    Notification { id: done; componentName: "plasma_workspace"; eventId: "notification"; iconName: "chronometer"; autoDelete: false }
    Ink { x: 24; y: 18; text: card.resting ? "Break" : "Focus"; font { pixelSize: 18; weight: Font.DemiBold } }
    Ink { x: 22; y: 42; text: Lib.mmss(card.remains); color: Look.accent; font { family: Look.bigFamily; pixelSize: 56; weight: Look.bigWeight; letterSpacing: -2; features: { "tnum": 1 } } }
    Column {
        anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: 30 }
        layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} }
        Tap { size: 28; name: card.running ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; text: card.running ? "Pause" : "Start"; onClicked: card.toggle() }
        Tap { anchors.horizontalCenter: parent.horizontalCenter; size: 20; enabled: card.running || card.resting || card.remains < card.whole; name: "edit-undo-symbolic"; text: "Start over"; onClicked: card.set({}) }
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 24 }
        height: 8; radius: 4
        color: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
        Rectangle { height: 8; radius: 4; color: Look.highlight; visible: width >= 1; width: parent.width * Math.max(0, Math.min(1, 1 - card.remains / card.whole)) }
    }
}
