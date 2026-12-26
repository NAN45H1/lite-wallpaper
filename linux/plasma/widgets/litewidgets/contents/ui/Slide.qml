import QtQuick

// A level to drag, or to turn with the wheel
Item {
    id: root
    property string name
    property real value: 0
    property bool soft: false           // On bare wallpaper
    signal moved(real to)
    implicitHeight: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: name + " " + Math.round(value * 100) + "%"
    Keys.onLeftPressed: root.moved(Math.max(0, value - 0.05))
    Keys.onRightPressed: root.moved(Math.min(1, value + 0.05))
    readonly property real part: Math.max(0, Math.min(1, value))
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: 8; radius: 4
        color: root.soft ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
        Rectangle { width: knob.x + 8; height: 8; radius: 4; color: Look.accent }
    }
    Rectangle { id: knob; anchors.verticalCenter: parent.verticalCenter; x: (parent.width - width) * root.part; width: 18; height: 18; radius: 9; color: Look.accent; border { width: root.activeFocus ? 3 : 0; color: Look.highlight } }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function aim(x) { root.moved(Math.max(0, Math.min(1, (x - 9) / (width - 18)))); }
        onPressed: mouse => aim(mouse.x)
        onPositionChanged: mouse => aim(mouse.x)
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + event.angleDelta.y / 2400)))
    }
}
