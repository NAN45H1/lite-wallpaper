import QtQuick
import Quickshell.Widgets
ClippingRectangle {
    height: width
    color: Now.well
    Sign { anchors.centerIn: parent; size: parent.width * 0.45; source: "emblem-music-symbolic" }
    Image { anchors.fill: parent; source: Now.art; asynchronous: true; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(200, 200) }
}
