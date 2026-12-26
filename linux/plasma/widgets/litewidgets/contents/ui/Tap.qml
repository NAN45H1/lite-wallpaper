import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

// A round icon button
T.AbstractButton {
    id: button
    property string name
    property string letter          // Shown instead of an icon
    property color ink: Look.ink
    property real size: 20
    implicitWidth: size + 16
    implicitHeight: size + 16
    Accessible.name: text
    opacity: enabled ? 1 : 0.35
    background: Rectangle { radius: width / 2; color: button.ink; opacity: button.down ? 0.28 : button.hovered || button.visualFocus ? 0.16 : 0 }
    contentItem: Item { Ink { anchors.centerIn: parent; anchors.verticalCenterOffset: -2; visible: button.letter; text: button.letter; font { pixelSize: button.size * 1.5; weight: Font.DemiBold } } Kirigami.Icon { visible: !button.letter; anchors.centerIn: parent; width: button.size; height: width; source: button.name; isMask: true; color: button.ink } }
}
