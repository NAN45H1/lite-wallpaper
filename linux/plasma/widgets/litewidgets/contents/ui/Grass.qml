import QtQuick

// Grass that grows as something passes. The grown grass on the left and the short grass on the right are drawn once;
// only the few blades in between, which rise slowly one after another, are drawn again while time passes.
Item {
    id: root
    property real part: 0           // 0 to 1
    readonly property int blades: 38
    readonly property int slope: 5          // Blades that grow at the same time
    readonly property real gap: width / blades
    readonly property real foot: height - 2
    // In blades. It follows the time in small steps, and takes a second for a jump.
    property real at: part * blades
    property bool ready: false
    onPartChanged: { const to = part * blades; if (ready && Math.abs(to - at) > 0.5) { settle.to = to; settle.restart(); } else if (!settle.running) at = to; ready = true; }
    NumberAnimation { id: settle; target: root; property: "at"; duration: 1000; easing.type: Easing.InOutQuad }
    readonly property int first: Math.floor(at) - 2     // The leftmost blade that may still grow
    readonly property real from: Math.max(0, Math.min(blades, first)) * gap
    readonly property real till: Math.max(0, Math.min(blades, first + slope + 2)) * gap
    // How far a blade is, 0 to 1, slow at both ends
    function grown(i) { const g = Math.max(0, Math.min(1, (at - i + slope - 1.5) / slope)); return g * g * (3 - 2 * g); }

    // The same meadow every time
    function noise(n) { const x = Math.sin(n * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); }
    component Strip: Canvas {
        property int low: 0                 // The blades to draw, and how far each is
        property int high: root.blades - 1
        property var far: i => 1
        property real start: 0              // Where this piece begins
        readonly property color ink: Look.ink
        readonly property color edge: Look.halo
        readonly property color behind: Look.moon ? "#6f9470" : "#a1bb57"
        scale: 0.5; transformOrigin: Item.TopLeft       // Drawn at twice the size: sharp when the widget is made larger
        onInkChanged: requestPaint()
        onEdgeChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"), foot = root.foot;
            c.reset(); c.scale(2, 2); c.translate(-start, 0); c.lineWidth = 1;
            const blade = (seed, x, h, fill, line) => {
                const lean = 12 * root.noise(seed + 200) - 5, tip = Math.max(1, Math.min(root.width - 1, x + lean));
                c.fillStyle = fill; c.strokeStyle = line;
                c.beginPath();
                c.moveTo(x - 1.8, foot);
                c.quadraticCurveTo(x - 1.6, foot - h * 0.55, tip, foot - h);
                c.quadraticCurveTo(x + 1.8, foot - h * 0.45, x + 1.8, foot);
                c.stroke(); c.fill();
            };
            for (let i = Math.max(0, low); i <= Math.min(root.blades - 1, high); i++) { const g = far(i); if (g > 0) blade(i + 100, root.gap * (i + 0.95), foot * (0.4 + 0.6 * root.noise(i + 100)) * g, Qt.alpha(behind, g), Qt.alpha(edge, g)); }
            for (let i = Math.max(0, low); i <= Math.min(root.blades - 1, high); i++) {
                const g = far(i), n = root.noise(i), stub = 0.2 + 0.12 * n;
                blade(i, root.gap * (i + 0.5), foot * (stub + (0.5 + 0.5 * n - stub) * g), Qt.alpha(ink, 0.45 + 0.55 * g), Qt.alpha(edge, 0.6 + 0.4 * g));
            }
            // The ground, lighter where the grass still has to grow
            for (let i = Math.max(0, low); i <= Math.min(root.blades - 1, high); i++) { c.fillStyle = Qt.alpha(ink, 0.45 + 0.55 * far(i)); c.fillRect(root.gap * i, foot, root.gap, 2); }
        }
    }
    Item { width: root.from; height: root.height; clip: true; Strip { width: root.width * 2; height: root.height * 2 } }
    Item { x: root.till; width: root.width - x; height: root.height; clip: true; Strip { x: -root.till; width: root.width * 2; height: root.height * 2; far: i => 0 } }
    Item {
        x: root.from; width: root.till - x; height: root.height; clip: true
        Strip {
            id: growing
            width: (root.slope + 2) * root.gap * 2; height: root.height * 2
            start: root.from
            // Neighbours lean into it
            low: root.first - 2; high: root.first + root.slope + 3
            far: i => root.grown(i)
            readonly property real at: root.at
            onAtChanged: requestPaint()
        }
    }
}
