import QtQuick
import QtQuick.Window
import org.kde.plasma.private.volume

// How loud the sound was in the last seconds, as bars that wander to the left
Card {
    id: card
    bare: true
    readonly property int many: 42
    property var past: Array(many).fill(0)
    Player { id: music }
    SinkModel { id: sinks }
    readonly property bool live: music.playing && !Look.idle(Screen.name)
    VolumeMonitor { id: ear; target: card.live ? sinks.preferredSink : null }
    // Ten times a second is enough to look alive, and cheap. Afterwards the bars run out.
    Timer { interval: 100; repeat: true; running: card.live || card.past.some(v => v > 0); onTriggered: { card.past = card.past.slice(1).concat(card.live ? Math.pow(Math.min(1, ear.volume), 0.7) : 0); paper.requestPaint(); } }
    Canvas {
        id: paper
        anchors { fill: parent; margins: 14 }
        readonly property color ink: Look.accent
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"), gap = width / card.many, w = gap * 0.55;
            c.reset(); c.fillStyle = ink;
            card.past.forEach((v, i) => { const h = w + v * (height - w); c.beginPath(); c.roundedRect(i * gap + (gap - w) / 2, (height - h) / 2, w, h, w / 2, w / 2); c.fill(); });
        }
    }
}
