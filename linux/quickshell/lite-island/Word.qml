import QtQuick
Text { color: Now.ink; font { family: Qt.fontFamilies().includes(Now.cfg.font) ? Now.cfg.font : Application.font.family; pixelSize: 13; weight: Font.Medium } textFormat: Text.PlainText; elide: Text.ElideRight }
