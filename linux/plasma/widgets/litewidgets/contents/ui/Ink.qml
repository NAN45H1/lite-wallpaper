import QtQuick

Text {
    color: Look.ink
    font.family: Look.family
    font { pixelSize: 14; weight: Font.Medium }
    textFormat: Text.PlainText
    style: Look.shadow ? Text.Raised : Text.Normal
    styleColor: "#66000000"
}
