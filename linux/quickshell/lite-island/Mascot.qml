import QtQuick
import QtQuick.Shapes

// The small face. It only moves when something happens, and blinks now and then.
Item {
    id: root
    property real size: 20
    property bool awake: false      // The pointer is near
    readonly property string kind: Now.cfg.mascot
    readonly property string mood: Now.low ? "low" : awake ? "awake" : Now.playing ? "happy" : Now.timing ? "focus" : Now.date.getHours() < 6 ? "sleepy" : "calm"
    property bool shut: false
    property real glance: 0
    visible: kind !== "off"
    width: visible ? size * 1.3 : 0
    height: size
    Timer { running: root.visible && root.kind !== "pulse"; repeat: true; interval: 4200; onTriggered: { interval = 3000 + Math.random() * 5000; root.glance = root.mood === "calm" ? [-1, 0, 0, 1][Math.floor(Math.random() * 4)] : 0; root.shut = true; open.start(); } }
    Timer { id: open; interval: 130; onTriggered: root.shut = false }

    Shape {     // Ears
        visible: root.kind === "cat"
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"; fillColor: Now.ink; PathSvg { path: `M ${root.width * 0.08} ${root.size * 0.5} L ${root.width * 0.1} 0 L ${root.width * 0.42} ${root.size * 0.26} L ${root.width * 0.58} ${root.size * 0.26} L ${root.width * 0.9} 0 L ${root.width * 0.92} ${root.size * 0.5} Z` } }
    }
    Rectangle { visible: root.kind === "cat"; x: parent.width * 0.06; y: parent.height * 0.2; width: parent.width * 0.88; height: parent.height * 0.78; radius: height * 0.46; color: Now.ink }
    Row {
        visible: root.kind === "eyes" || root.kind === "cat"
        x: (parent.width - width) / 2 + root.glance * root.size * 0.1
        y: parent.height * (root.kind === "cat" ? 0.58 : 0.5) - height / 2
        height: root.size * 0.6
        spacing: root.size * (root.kind === "cat" ? 0.24 : 0.2)
        Behavior on x { NumberAnimation { duration: 160 } }
        Repeater {
            model: 2
            Item {
                width: root.size * (root.kind === "cat" ? 0.15 : 0.32); height: parent.height
                readonly property color ink: root.kind === "cat" ? Now.light ? "white" : "#0b0c10" : root.mood === "low" ? "#ff7a7a" : Now.ink
                Rectangle {
                    visible: root.mood !== "happy"
                    anchors.centerIn: parent
                    width: parent.width; radius: width / 2; color: parent.ink
                    height: root.shut ? 2 : root.size * (root.kind === "cat" ? 0.28 : { awake: 0.56, focus: 0.24, sleepy: 0.14, low: 0.2 }[root.mood] ?? 0.46)
                    Behavior on height { NumberAnimation { duration: 90 } }
                }
                Shape {     // Smiling
                    visible: root.mood === "happy"
                    anchors.centerIn: parent
                    width: parent.width; height: width * 0.6
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: parent?.parent?.ink ?? Now.ink; strokeWidth: root.size * 0.1; fillColor: "transparent"; capStyle: ShapePath.RoundCap; startX: 0; startY: root.size * 0.18; PathQuad { x: root.size * (root.kind === "cat" ? 0.15 : 0.32); y: root.size * 0.18; controlX: x / 2; controlY: -root.size * 0.16 } }
                }
            }
        }
    }
    Item {
        visible: root.kind === "pulse"
        anchors.centerIn: parent
        width: root.size * 0.9; height: width
        Rectangle { anchors.centerIn: parent; width: parent.width * (root.awake || Now.playing ? 1 : 0.75); height: width; radius: width / 2; color: Qt.alpha(Now.glow, 0.3); Behavior on width { NumberAnimation { duration: 400 } } }
        Rectangle { anchors.centerIn: parent; width: parent.width * 0.45; height: width; radius: width / 2; color: Now.low ? "#ff7a7a" : Now.glow }
    }
}
