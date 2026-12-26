import QtQuick
// How full the battery is
Row {
    visible: !!Now.battery
    spacing: 5
    Sign { visible: Now.charging; anchors.verticalCenter: parent.verticalCenter; source: "battery-charging-symbolic"; size: 14; color: Now.good }
    Word { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Now.charge * 100) + "%"; font { pixelSize: 14; weight: Font.DemiBold } color: Now.low ? Now.warning : Now.ink }
}
