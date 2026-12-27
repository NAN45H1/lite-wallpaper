import QtQuick
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasmoid

Card {
    id: card
    readonly property var about: ({ cpu: ["Processor", "cpu/all/usage", "%"], ram: ["Memory", "memory/physical/usedPercent", "%"], gpu: ["Graphics", "gpu/all/usage", "%"], temp: ["Heat", "cpu/all/averageTemperature", "°"] })[Plasmoid.configuration.graph] ?? ["Processor", "cpu/all/usage", "%"]
    readonly property bool hot: about[2] === "°" && value > 85
    readonly property real value: Number(sensor.value) || 0
    onAboutChanged: trace.past = []
    Sensors.Sensor { id: sensor; sensorId: card.about[1]; updateRateLimit: 2000 }
    Item {
        anchors { fill: parent; margins: 22 }
        Ink { text: card.hot ? "Too hot" : card.about[0]; anchors.baseline: number.baseline; font { pixelSize: 17; weight: Font.DemiBold } }
        Ink { id: number; anchors.right: parent.right; y: -6; text: sensor.status === Sensors.Sensor.Ready ? Math.round(card.value) + card.about[2] : "–"; color: Look.accent; font { pixelSize: 30; weight: Font.DemiBold; features: { "tnum": 1 } } }
        Trace { id: trace; anchors { fill: parent; topMargin: 40 } value: card.value; ready: sensor.status === Sensors.Sensor.Ready; ink: card.hot ? Look.warning : Look.accent }
    }
}
