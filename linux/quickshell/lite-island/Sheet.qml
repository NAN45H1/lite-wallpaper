import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "lib.js" as Lib

// One piece of the island: the glow, the glass and its rim
Item {
    id: root
    property real round: height / 2
    property real ear: 0
    property bool lit: false
    property Item back: null        // The blurred wallpaper, as large as the window
    property point at: Qt.point(x, y)
    readonly property string line: Lib.outline(width, height, round, ear)
    RectangularShadow {
        anchors { fill: parent; topMargin: root.ear ? 8 : 2 }
        radius: root.round
        blur: root.lit ? 34 : 18
        offset.y: root.lit ? 5 : 2
        color: Now.moss ? Qt.alpha(Now.grass.shadow, root.lit ? 0.45 : 0.3) : Qt.alpha(Now.glow, root.lit ? 0.5 : 0.28)
        Behavior on blur { NumberAnimation { duration: 250 } }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: Now.sheet[0] && Now.picture !== ""
        ShapePath { strokeColor: "transparent"; fillItem: root.back; fillTransform: PlanarTransform.fromTranslate(-root.at.x, -root.at.y); PathSvg { path: root.line } }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { fillColor: Now.sheet[1]; strokeColor: Now.sheet[2]; strokeWidth: Now.cfg.surface === "frame" ? 1.5 : 1; PathSvg { path: root.line } }
    }
}
