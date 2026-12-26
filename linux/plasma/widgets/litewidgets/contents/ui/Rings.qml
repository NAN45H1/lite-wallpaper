import QtQuick
import QtQuick.Shapes
import org.kde.ksysguard.sensors as Sensors

Card {
    id: card
    Row {
        anchors.centerIn: parent
        Repeater {
            model: [["CPU", "cpu/all/usage"], ["RAM", "memory/physical/usedPercent"], ["GPU", "gpu/all/usage"]]
            Item {
                id: ring
                required property var modelData
                readonly property real used: Math.max(0, Math.min(100, Number(sensor.value) || 0))
                width: 112; height: 120
                Sensors.Sensor { id: sensor; sensorId: ring.modelData[1]; updateRateLimit: 2000 }
                Shape {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 4; width: 84; height: 84
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: "#33ffffff"; strokeWidth: 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 42; centerY: 42; radiusX: 38; radiusY: 38; startAngle: 135; sweepAngle: 270 } }
                    ShapePath { strokeColor: card.accent; strokeWidth: 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 42; centerY: 42; radiusX: 38; radiusY: 38; startAngle: 135; sweepAngle: 2.7 * ring.used } }
                }
                Ink { anchors.horizontalCenter: parent.horizontalCenter; y: 35; text: sensor.status === Sensors.Sensor.Ready ? Math.round(ring.used) + "%" : "–"; font { pixelSize: 17; weight: Font.Medium } }
                Ink { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } text: ring.modelData[0]; font { pixelSize: 11; letterSpacing: 1 } opacity: 0.75 }
            }
        }
    }
}
