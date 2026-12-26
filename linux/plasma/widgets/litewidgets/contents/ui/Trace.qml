import QtQuick
import QtQuick.Window

// The last two minutes of a number as a line with a soft fill
Canvas {
    id: root
    property real value: 0
    property bool ready: true
    property real most: 100             // The top of the graph; 0 takes the highest one there is
    property var past: []
    readonly property real peak: most > 0 ? most : Math.max(1, ...past) * 1.1
    property real shared: 0             // A higher top, from a graph beside this one
    property color ink: Look.accent
    property bool filled: true
    readonly property bool idle: Look.idle(Screen.name)      // Screen is only known to items, not to the timer
    readonly property int places: 60
    Timer { interval: 2000; repeat: true; triggeredOnStart: true; running: root.ready && !root.idle; onTriggered: root.past = root.past.concat(root.value).slice(-root.places) }
    onPastChanged: requestPaint()
    onSharedChanged: requestPaint()
    onInkChanged: requestPaint()
    onPaint: {
        const c = getContext("2d"), high = Math.max(peak, shared), n = past.length, x = i => width - 2 - (n - 1 - i) * (width - 4) / (places - 1), y = v => height - 2 - Math.max(0, Math.min(1, v / high)) * (height - 6);
        c.reset();
        if (n < 2) return;
        const line = () => { c.beginPath(); past.forEach((v, i) => i ? c.lineTo(x(i), y(v)) : c.moveTo(x(0), y(v))); };
        if (filled) { line(); c.lineTo(x(n - 1), height); c.lineTo(x(0), height); c.closePath(); c.fillStyle = Qt.alpha(ink, 0.22); c.fill(); }
        line(); c.lineJoin = "round"; c.lineCap = "round"; c.lineWidth = 3; c.strokeStyle = ink; c.stroke();
    }
}
