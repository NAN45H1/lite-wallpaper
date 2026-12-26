import QtQuick
// Dancing bars while music plays. They step, which costs far less than a smooth motion.
Row {
    id: root
    property var levels: [0.3, 0.6, 0.45, 0.75, 0.35]
    height: 16
    spacing: 2.5
    Timer { running: Now.playing && root.visible; repeat: true; interval: 130; onTriggered: root.levels = root.levels.map(l => Math.max(0.2, Math.min(1, l * 0.45 + Math.random() * 0.65))) }
    Repeater { model: 5; Rectangle { required property int index; anchors.verticalCenter: parent.verticalCenter; width: 3; radius: 1.5; height: root.height * (Now.playing ? root.levels[index] : 0.22); color: Now.glow } }
}
