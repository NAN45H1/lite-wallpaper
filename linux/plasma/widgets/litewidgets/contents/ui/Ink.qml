import QtQuick

Text {
    color: Look.ink
    font.family: Look.family
    font { pixelSize: 14; weight: Font.Medium }
    textFormat: Text.PlainText
    // A thin edge where there is no frosted glass behind the letters
    style: Look.shadow || Look.blur === 0 ? Text.Outline : Text.Normal
    styleColor: Qt.alpha(Look.halo, 0.85)
}
