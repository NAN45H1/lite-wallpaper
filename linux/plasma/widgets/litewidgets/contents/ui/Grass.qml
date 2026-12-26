import QtQuick

// Grass that grows from left to right as something passes. Both halves are drawn once; afterwards only the border between them moves, a whole blade at a time.
Item {
    id: root
    property real part: 0           // 0 to 1
    readonly property int blades: 38
    readonly property real border: Math.round(part * blades) * width / blades
    readonly property real tall: height - 2
    // The same meadow every time
    function noise(n) { const x = Math.sin(n * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); }
    component Strip: Canvas {
        id: strip
        property bool grown
        readonly property color ink: Look.ink
        readonly property color edge: Look.halo
        readonly property color behind: Look.moon ? "#6f9470" : "#a1bb57"
        width: root.width * 2; height: root.height * 2; scale: 0.5; transformOrigin: Item.TopLeft      // Sharp when the widget is made larger
        onInkChanged: requestPaint()
        onEdgeChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"), gap = root.width / root.blades, foot = root.tall;
            c.reset(); c.scale(2, 2);
            c.lineWidth = 1; c.strokeStyle = grown ? edge : Qt.alpha(edge, 0.6);
            const blade = (seed, x, low, high) => {
                const h = foot * (low + (high - low) * root.noise(seed)), tip = Math.max(1, Math.min(root.width - 1, x - 5 + 12 * root.noise(seed + 200))), y = foot - h;
                c.beginPath();
                c.moveTo(x - 1.8, foot);
                c.quadraticCurveTo(x - 1.6, foot - h * 0.55, tip, y);
                c.quadraticCurveTo(x + 1.8, foot - h * 0.45, x + 1.8, foot);
                c.stroke(); c.fill();
            };
            if (grown) { c.fillStyle = behind; for (let i = 0; i < root.blades; i++) blade(i + 100, gap * (i + 0.95), 0.4, 1); }
            c.fillStyle = grown ? ink : Qt.alpha(ink, 0.45);
            for (let i = 0; i < root.blades; i++) blade(i, gap * (i + 0.5), grown ? 0.5 : 0.2, grown ? 1 : 0.32);
            c.fillRect(0, foot, root.width, 2);
        }
    }
    Item { width: root.border; height: root.height; clip: true; Strip { grown: true } }
    Item { x: root.border; width: root.width - x; height: root.height; clip: true; Strip { x: -root.border; grown: false } }
}
