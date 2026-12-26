import QtQuick
import org.kde.plasma.plasmoid

Card {
    id: card
    paper: Plasmoid.configuration.notePaper || "transparent"
    readonly property color letters: paper.a > 0 ? "#1c1c1e" : Look.ink
    function save() { late.stop(); if (Plasmoid.configuration.note !== edit.text) Plasmoid.configuration.note = edit.text; }
    Timer { id: late; interval: 800; onTriggered: card.save() }
    Component.onDestruction: save()
    Flickable {
        id: view
        anchors { fill: parent; margins: 20 }
        clip: true
        contentHeight: edit.height
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} }
        Ink { visible: card.halo; width: edit.width; text: edit.text; wrapMode: Text.Wrap; font: edit.font }       // The thin edge, which a TextEdit has not got
        TextEdit {
            id: edit
            width: view.width
            height: Math.max(view.height, implicitHeight)
            text: Plasmoid.configuration.note
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            color: card.letters
            selectionColor: card.letters
            selectedTextColor: card.letters.hslLightness > 0.5 ? "#111111" : "white"
            font { family: Look.family; pixelSize: Plasmoid.configuration.noteSize; weight: Font.DemiBold }
            Accessible.name: "Note"
            onTextChanged: if (activeFocus) late.restart()
            onActiveFocusChanged: if (!activeFocus) card.save()
            Keys.onEscapePressed: focus = false
            onCursorRectangleChanged: { const r = cursorRectangle; if (r.y < view.contentY) view.contentY = r.y; else if (r.y + r.height > view.contentY + view.height) view.contentY = r.y + r.height - view.height; }
            HoverHandler { cursorShape: Qt.IBeamCursor }
        }
    }
    Ink { x: 20; y: 20; visible: !edit.text && !edit.activeFocus; text: "Click to write a note"; color: card.letters; style: card.paper.a > 0 ? Text.Normal : Look.outline ? Text.Outline : Text.Normal; font { pixelSize: edit.font.pixelSize; weight: Font.DemiBold } }
}
