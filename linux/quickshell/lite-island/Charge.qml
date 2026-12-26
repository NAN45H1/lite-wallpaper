import QtQuick
// How full the battery is
Row {
    visible: !!Now.battery
    spacing: 5
    Sign { visible: Now.charging; anchors.verticalCenter: parent.verticalCenter; source: "battery-charging-symbolic"; size: 14; color: "#2ce69b" }
    Word { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Now.charge * 100) + "%"; font.weight: Font.DemiBold; color: Now.low ? "#ff7a7a" : Now.ink }
}
