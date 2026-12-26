import QtQuick
import org.kde.ksysguard.sensors as Sensors

Card {
    id: card
    Sensors.Sensor { id: count; sensorId: "cpu/all/coreCount" }
    Sensors.Sensor { id: speed; sensorId: "cpu/all/averageFrequency"; updateRateLimit: 2000 }
    Item {
        anchors { fill: parent; margins: 22; topMargin: 18 }
        Ink { text: "Cores"; font { pixelSize: 17; weight: Font.DemiBold } }
        Ink { anchors.right: parent.right; text: speed.status === Sensors.Sensor.Ready ? (speed.value / 1000).toFixed(1) + " GHz" : ""; font { pixelSize: 17; weight: Font.DemiBold; features: { "tnum": 1 } } }
        Row {
            id: bars
            anchors { fill: parent; topMargin: 34 }
            readonly property int many: Math.min(64, Number(count.value) || 0)
            readonly property real each: width / Math.max(1, many)
            Repeater {
                model: bars.many
                Item {
                    id: one
                    required property int index
                    width: bars.each; height: bars.height
                    Sensors.Sensor { id: core; sensorId: "cpu/cpu" + one.index + "/usage"; updateRateLimit: 2000 }
                    Rectangle {
                        id: track
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(22, parent.width * 0.7); height: parent.height; radius: width / 2
                        color: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; radius: Math.min(width, height) / 2; color: Look.accent; height: Math.max(6, parent.height * Math.min(1, (Number(core.value) || 0) / 100)); Behavior on height { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } } }
                    }
                }
            }
        }
    }
}
