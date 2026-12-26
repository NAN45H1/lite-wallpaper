import QtQuick

// A line to type in
TextInput {
    id: line
    property string hint
    color: Look.ink
    selectionColor: Look.accent
    selectedTextColor: Look.on(Look.accent)
    font { family: Look.family; pixelSize: 17; weight: Font.DemiBold }
    verticalAlignment: TextInput.AlignVCenter
    clip: true
    selectByMouse: true
    Accessible.name: hint
    Keys.onEscapePressed: { clear(); focus = false; }
    Ink { anchors.verticalCenter: parent.verticalCenter; visible: !line.text && !line.activeFocus; text: line.hint; font: line.font }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 2; radius: 1; color: Look.ink; visible: line.activeFocus }
    HoverHandler { cursorShape: Qt.IBeamCursor }
}
