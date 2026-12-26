import QtQuick

Item {
    width: 38; height: 38
    Repeater { model: 8; Rectangle { required property int index; readonly property real turn: (index + 0.5) * Math.PI / 4; x: 19 + 13 * Math.cos(turn) - 6; y: 19 + 13 * Math.sin(turn) - 6; width: 12; height: 12; radius: 6; color: "white" } }
    Rectangle { anchors.centerIn: parent; width: 25; height: 25; radius: 12.5; color: Look.highlight }
}
