import QtQuick
// Something to click
Item {
    id: root
    property string name
    property bool plain: false
    readonly property alias hovered: area.containsMouse
    signal clicked()
    opacity: enabled ? 1 : 0.4
    scale: area.pressed ? 0.93 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: clicked()
    Rectangle { anchors.fill: parent; radius: Math.min(height / 2, 14); color: Now.ink; opacity: !root.plain && area.containsMouse ? 0.12 : 0; Behavior on opacity { NumberAnimation { duration: 100 } } }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.clicked() }
}
