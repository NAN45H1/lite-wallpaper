import QtQuick
import QtQuick.Shapes
import org.kde.plasma.clock
import org.kde.plasma.plasmoid
import "lib.js" as Lib

// The way of the sun over the day, and the moon
Card {
    id: card
    readonly property var cfg: Plasmoid.configuration
    readonly property var sun: cfg.town ? Lib.sun(clock.dateTime, cfg.latitude, cfg.longitude) : null
    readonly property real part: sun?.rise ? (clock.dateTime - sun.rise) / (sun.set - sun.rise) : -1
    readonly property bool up: part >= 0 && part <= 1
    readonly property real age: Lib.moon(clock.dateTime)
    function time(d) { return Qt.formatTime(d, cfg.clock12 ? "h:mm ap" : "HH:mm"); }
    Clock { id: clock }
    Ink { anchors.centerIn: parent; visible: !card.cfg.town; text: "Choose your town in the settings"; font { pixelSize: 16; weight: Font.DemiBold } }
    Item {
        visible: card.cfg.town !== ""
        anchors { fill: parent; margins: 22 }
        Shape {
            visible: !!card.sun?.rise
            width: 176; height: 90
            preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeColor: !card.up ? Qt.alpha(Look.ink, 0.45) : card.halo ? Qt.alpha(Look.halo, 0.5) : Qt.alpha(Look.ink, 0.25); strokeWidth: 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 88; centerY: 88; radiusX: 80; radiusY: 80; startAngle: 180; sweepAngle: 180 } }
            ShapePath { strokeColor: card.up ? Look.accent : "transparent"; strokeWidth: 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 88; centerY: 88; radiusX: 80; radiusY: 80; startAngle: 180; sweepAngle: 180 * Math.max(0.001, Math.min(1, card.part)) } }
        }
        Rectangle { visible: card.up; width: 22; height: 22; radius: 11; color: Look.highlight; border { width: 2; color: Look.halo } x: 88 - 80 * Math.cos(Math.PI * card.part) - 11; y: 88 - 80 * Math.sin(Math.PI * card.part) - 11 }
        Ink { x: 0; width: 176; horizontalAlignment: Text.AlignHCenter; y: 52; text: card.sun?.always ? (card.sun.always === "up" ? "Midnight sun" : "Polar night") : card.up ? "Sun is up" : "Sun is down"; font { pixelSize: 16; weight: Font.DemiBold } }
        Ink { visible: !!card.sun?.rise; anchors.bottom: parent.bottom; text: card.time(card.sun?.rise ?? clock.dateTime); font { pixelSize: 17; weight: Font.DemiBold } }
        Ink { visible: !!card.sun?.rise; anchors.bottom: parent.bottom; x: 176 - width; text: card.time(card.sun?.set ?? clock.dateTime); font { pixelSize: 17; weight: Font.DemiBold } }
        Column {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 96; spacing: 10
            Canvas {
                id: moon
                anchors.horizontalCenter: parent.horizontalCenter
                width: 128; height: 128; scale: 0.5
                property real age: Math.round(card.age * 60) / 60
                property color ink: Look.ink
                onAgeChanged: requestPaint()
                onInkChanged: requestPaint()
                onPaint: {      // The light half, and an ellipse that adds to it or takes from it
                    const c = getContext("2d"), r = 60, light = age < 0.5, k = Math.cos(2 * Math.PI * age);
                    c.reset(); c.translate(64, 64); if (!light) c.scale(-1, 1);
                    c.fillStyle = Qt.alpha(Look.halo, 0.55); c.beginPath(); c.arc(0, 0, r, 0, 2 * Math.PI); c.fill();
                    c.fillStyle = ink; c.beginPath(); c.arc(0, 0, r, -Math.PI / 2, Math.PI / 2);
                    for (let i = 0; i <= 40; i++) { const a = Math.PI / 2 - Math.PI * i / 40; c.lineTo(k * r * Math.cos(a), r * Math.sin(a)); }
                    c.fill();
                }
            }
            Ink { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: Lib.moonName(card.age); font { pixelSize: 15; weight: Font.DemiBold } }
        }
    }
}
