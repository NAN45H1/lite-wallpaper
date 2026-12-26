import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "lib.js" as Lib

Card {
    id: card
    Sensors.Sensor { id: down; sensorId: "network/all/download"; updateRateLimit: 2000 }
    Sensors.Sensor { id: up; sensorId: "network/all/upload"; updateRateLimit: 2000 }
    component Side: Column {
        id: side
        property string name
        property color ink
        property var sensor
        Row { spacing: 7; Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; radius: 5; color: side.ink } Ink { text: side.name; font { pixelSize: 15; weight: Font.DemiBold } } }
        Ink { text: Lib.bytes(Number(side.sensor.value) || 0) + "/s"; font { pixelSize: 21; weight: Font.DemiBold; features: { "tnum": 1 } } }
    }
    Item {
        anchors { fill: parent; margins: 22; topMargin: 16 }
        Side { name: "Download"; ink: Look.accent; sensor: down }
        Side { x: parent.width / 2 + 8; name: "Upload"; ink: Look.highlight; sensor: up }
        Trace { id: a; anchors { fill: parent; topMargin: 58 } most: 0; shared: b.peak; value: Number(down.value) || 0; ready: down.status === Sensors.Sensor.Ready }
        Trace { id: b; anchors.fill: a; most: 0; shared: a.peak; filled: false; ink: Look.highlight; value: Number(up.value) || 0; ready: up.status === Sensors.Sensor.Ready }
    }
}
