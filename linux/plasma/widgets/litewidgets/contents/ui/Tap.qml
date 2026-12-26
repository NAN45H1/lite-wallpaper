import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

// A round icon button
T.AbstractButton {
    id: button
    property string name
    implicitWidth: 34
    implicitHeight: 34
    Accessible.name: text
    opacity: enabled ? 1 : 0.35
    background: Rectangle { radius: width / 2; color: "white"; opacity: button.down ? 0.25 : button.hovered || button.visualFocus ? 0.14 : 0 }
    contentItem: Item { Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: button.name; isMask: true; color: "white" } }
}
