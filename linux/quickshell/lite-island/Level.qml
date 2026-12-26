import QtQuick
import Quickshell.Widgets
// A wide level to drag, with its picture inside
Item {
    id: root
    property string name
    property string icon
    property real value: 0
    signal moved(real to)
    height: 32
    Accessible.role: Accessible.Slider
    Accessible.name: name + " " + Math.round(value * 100) + "%"
    ClippingRectangle {
        anchors.fill: parent
        radius: height / 2
        color: Now.well
        Rectangle { height: parent.height; radius: height / 2; width: height + (parent.width - height) * Math.max(0, Math.min(1, root.value)); color: Now.ink; opacity: 0.93 }
    }
    Sign { x: 9; anchors.verticalCenter: parent.verticalCenter; source: root.icon; size: 15; color: Now.light ? "white" : "#111318" }
    Word { anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } text: Math.round(root.value * 100) + "%"; font.weight: Font.DemiBold; color: root.value > 0.88 ? Now.light ? "white" : "#111318" : Now.ink }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        function aim(x) { root.moved(Math.max(0, Math.min(1, (x - height / 2) / (width - height)))); }
        onPressed: mouse => aim(mouse.x)
        onPositionChanged: mouse => aim(mouse.x)
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + event.angleDelta.y / 2400)))
    }
}
