import QtQuick
import QtQuick.Shapes
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasmoid

Card {
    id: card
    readonly property var all: ({ cpu: ["CPU", "cpu/all/usage", "%"], ram: ["Memory", "memory/physical/usedPercent", "%"], gpu: ["Graphics", "gpu/all/usage", "%"], temp: ["Heat", "cpu/all/averageTemperature", "°"], disk: ["Disk", "disk/all/usedPercent", "%"] })
    Row {
        anchors.centerIn: parent
        Repeater {
            model: Plasmoid.configuration.rings.filter(k => card.all[k])
            Item {
                id: ring
                required property string modelData
                readonly property var about: card.all[modelData]
                readonly property real used: Math.max(0, Math.min(100, Number(sensor.value) || 0))
                readonly property bool hot: modelData === "temp" && used > 85
                width: 108; height: 116
                Sensors.Sensor { id: sensor; sensorId: ring.about[1]; updateRateLimit: 2000 }
                Shape {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 88; height: 88
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2); strokeWidth: 9; fillColor: "transparent"; PathAngleArc { centerX: 44; centerY: 44; radiusX: 39; radiusY: 39; startAngle: 0; sweepAngle: 360 } }
                    ShapePath { strokeColor: ring.hot ? Look.warning : Look.accent; strokeWidth: 9; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 44; centerY: 44; radiusX: 39; radiusY: 39; startAngle: -90; sweepAngle: 3.6 * ring.used } }
                }
                Ink { anchors.horizontalCenter: parent.horizontalCenter; y: 44 - height / 2; text: sensor.status === Sensors.Sensor.Ready ? Math.round(ring.used) + ring.about[2] : "–"; font { pixelSize: 22; weight: Font.DemiBold } }
                Ink { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } text: ring.hot ? "Too hot" : ring.about[0]; font { pixelSize: 16; weight: Font.DemiBold } layer { enabled: card.halo; smooth: true; textureSize: Qt.size(width * 2, height * 2); effect: Glow {} } }
            }
        }
    }
}
