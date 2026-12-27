import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// Rain, wind, waves or a meadow at night to listen to
Card {
    id: card
    property string on: ""
    property real loud: Plasmoid.configuration.scapeLevel / 100
    Timer { id: keep; interval: 500; onTriggered: Plasmoid.configuration.scapeLevel = Math.round(card.loud * 100) }
    Loader {
        id: loop
        active: card.on !== ""
        source: active ? "Loop.qml" : ""
        onLoaded: { item.volume = Qt.binding(() => card.loud * card.loud); item.source = Qt.binding(() => card.on ? Qt.resolvedUrl("../sounds/" + card.on + ".ogg") : ""); }
    }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 18; verticalCenter: parent.verticalCenter }
        spacing: 10
        Row {
            width: parent.width
            Repeater {
                model: [["rain", "Rain", "weather-showers-symbolic"], ["wind", "Wind", "weather-wind-symbolic"], ["waves", "Waves", "weather-fog-symbolic"], ["meadow", "Meadow", "weather-clear-night-symbolic"]]
                T.AbstractButton {
                    id: one
                    required property var modelData
                    readonly property bool lit: card.on === modelData[0]
                    width: parent.width / 4; height: 84
                    text: modelData[1]
                    onClicked: card.on = lit ? "" : modelData[0]
                    Accessible.checkable: true; Accessible.checked: lit
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    contentItem: Item {
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 54; height: 54; radius: 27; color: one.lit ? Look.highlight : Qt.alpha(Look.moss, one.hovered || one.visualFocus ? 1 : 0.86)
                            Kirigami.Icon { anchors.centerIn: parent; width: 26; height: 26; source: one.modelData[2]; isMask: true; color: one.lit ? Look.on(Look.highlight) : "#f6f9ea" } }
                        Ink { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } text: one.text; font { pixelSize: 15; weight: Font.DemiBold } }
                    }
                }
            }
        }
        Slide { width: parent.width; name: "Volume"; soft: card.halo; value: card.loud; onMoved: to => { card.loud = to; keep.restart(); } }
    }
}
