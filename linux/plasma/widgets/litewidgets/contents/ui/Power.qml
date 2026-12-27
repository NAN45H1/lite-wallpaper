import QtQuick
import org.kde.plasma.private.battery
import "lib.js" as Lib

// The battery of the laptop, and those of mice, headphones and the like
Card {
    id: card
    BatteryControlModel { id: all }
    Ink { anchors.centerIn: parent; visible: !all.hasBatteries; text: "No battery"; font { pixelSize: 16; weight: Font.DemiBold } }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        spacing: 12
        Repeater {
            model: all
            Item {
                id: one
                required property int index
                required property var model
                readonly property int percent: model.Percent
                readonly property bool laptop: model.IsPowerSupply
                readonly property bool charging: model.ChargeState === BatteryControlModel.Charging
                readonly property string more: !laptop ? "" : charging ? "Charging" : all.pluggedIn ? "Plugged in" : all.smoothedRemainingMsec > 0 ? Lib.lasting(all.smoothedRemainingMsec / 1000) + " left" : "On battery"
                visible: index < 4
                width: parent.width; height: laptop ? 62 : 36
                Ink { id: title; width: parent.width - number.width - 12; elide: Text.ElideRight; text: one.laptop ? "Laptop" : one.model.PrettyName; font { pixelSize: 17; weight: Font.DemiBold } }
                Ink { visible: one.laptop; y: 23; text: one.more; font { pixelSize: 15; weight: Font.DemiBold } }
                Ink { id: number; anchors.right: parent.right; y: one.laptop ? -2 : 0; text: one.percent + "%"; color: one.laptop ? Look.accent : Look.ink; font { pixelSize: one.laptop ? 34 : 17; weight: Font.DemiBold; features: { "tnum": 1 } } }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 8; radius: 4; color: card.halo ? Qt.alpha(Look.halo, 0.45) : Qt.alpha(Look.ink, 0.2)
                    Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * one.percent / 100); color: one.percent <= 15 && !one.charging ? Look.warning : one.charging ? Look.highlight : Look.accent } }
            }
        }
    }
}
