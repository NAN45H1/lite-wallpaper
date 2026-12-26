import QtQuick
import org.kde.plasma.plasmoid

// The see-through card behind a widget
Rectangle {
    radius: 22
    color: Qt.rgba(0.04, 0.04, 0.05, Plasmoid.configuration.opacity / 100)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, Plasmoid.configuration.opacity > 0 ? 0.16 : 0)
    readonly property color accent: Plasmoid.configuration.accent
}
