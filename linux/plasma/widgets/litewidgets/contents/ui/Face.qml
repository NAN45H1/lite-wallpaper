import QtQuick
import QtQuick.Shapes
import org.kde.plasma.clock
import "lib.js" as Lib

// More faces for the day clock
Item {
    id: face
    property var card
    readonly property string style: card?.style ?? ""
    readonly property string hours: card?.hours ?? ""
    readonly property string minutes: Qt.formatTime(clock.dateTime, "mm")
    readonly property date now: clock.dateTime
    Clock { id: clock }
    function day(f) { return Qt.locale().toString(now, f); }
    component Big: Ink { color: Look.accent; font { family: Look.bigFamily; weight: Look.bigWeight; features: { "tnum": 1 } } }

    Row {
        visible: face.style === "pill"
        anchors.centerIn: parent
        spacing: 18
        Big { anchors.verticalCenter: parent.verticalCenter; text: face.hours + ":" + face.minutes; font.pixelSize: 44 }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 2; height: 34; radius: 1; color: Look.ink; opacity: 0.5 }
        Ink { anchors.verticalCenter: parent.verticalCenter; text: face.day("ddd d MMM"); font { pixelSize: 20; weight: Font.DemiBold } }
    }

    Row {
        visible: face.style === "flip"
        anchors.centerIn: parent
        spacing: 10
        component Leaf: Rectangle {
            id: leaf
            property string want
            property string shown
            onWantChanged: if (shown) turn.restart(); else shown = want
            width: 136; height: 136; radius: Math.min(26, Look.corners)
            color: Qt.alpha(Look.moss, 0.86)
            Text { id: word; anchors.centerIn: parent; text: leaf.shown; color: Look.moon ? "#e6efdf" : "#f6f9ea"; font { family: Look.bigFamily; weight: Look.bigWeight; pixelSize: 84; features: { "tnum": 1 } } transform: Scale { id: fold; origin.y: word.height / 2 } }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 2; color: Look.halo; opacity: 0.8 }
            SequentialAnimation {
                id: turn
                NumberAnimation { target: fold; property: "yScale"; to: 0; duration: 100; easing.type: Easing.InCubic }
                ScriptAction { script: leaf.shown = leaf.want }
                NumberAnimation { target: fold; property: "yScale"; to: 1; duration: 200; easing.type: Easing.OutCubic }
            }
        }
        Leaf { want: face.hours.padStart(2, "0") }
        Leaf { want: face.minutes }
    }

    Item {
        visible: face.style === "dial"
        anchors.centerIn: parent
        width: 200; height: 200
        layer { enabled: face.card?.halo ?? false; smooth: true; textureSize: Qt.size(400, 400); effect: Glow {} }
        Repeater { model: 60; Rectangle { required property int index; readonly property bool hour: index % 5 === 0; x: 100 - width / 2; y: 2; width: hour ? 6 : 2; height: hour ? 22 : 9; radius: 1; color: Look.ink; transform: Rotation { origin.x: width / 2; origin.y: 98; angle: index * 6 } } }
        component Hand: Rectangle { id: hand; property real angle; property real reach; x: 100 - width / 2; y: 100 - reach; height: reach + 16; radius: width / 2; color: Look.accent; transform: Rotation { origin.x: width / 2; origin.y: reach; angle: hand.angle } }
        Hand { id: h; width: 10; reach: 56; angle: (face.now.getHours() % 12 + face.now.getMinutes() / 60) * 30 }
        Hand { id: m; width: 7; reach: 84; angle: face.now.getMinutes() * 6 }
        Rectangle { anchors.centerIn: parent; width: 16; height: 16; radius: 8; color: Look.highlight }
    }

    Column {
        visible: face.style === "dots"
        anchors.centerIn: parent
        spacing: 12
        Dots { anchors.horizontalCenter: parent.horizontalCenter; step: 10; ink: Look.accent; rows: face.style === "dots" ? Lib.dots(face.hours + ":" + face.minutes) : [] }
        Ink { anchors.horizontalCenter: parent.horizontalCenter; text: face.day("dddd d MMMM"); font { pixelSize: 17; weight: Font.DemiBold } }
    }

    Column {
        visible: face.style === "words"
        anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
        Repeater {
            model: face.style === "words" ? Lib.spoken(face.now.getHours(), face.now.getMinutes()) : []
            Big { required property string modelData; text: modelData; font { pixelSize: 42; letterSpacing: -1 } }
        }
        Ink { topPadding: 8; text: face.day("dddd d MMMM"); font { pixelSize: 17; weight: Font.DemiBold } }
    }

    Row {
        visible: face.style === "binary"
        anchors.centerIn: parent
        spacing: 14
        Repeater {
            model: (face.hours.padStart(2, "0") + face.minutes).split("")
            Column {
                required property string modelData
                spacing: 8
                Repeater { model: Lib.bits(Number(parent.modelData)); Rectangle { required property bool modelData; width: 28; height: 28; radius: 14; color: modelData ? Look.accent : "transparent"; border { width: modelData ? 0 : 2; color: Qt.alpha(Look.ink, 0.85) } } }
                Ink { anchors.horizontalCenter: parent.horizontalCenter; text: parent.modelData; font { pixelSize: 17; weight: Font.DemiBold } }
            }
        }
    }

    Row {
        visible: face.style === "kanji"
        anchors.centerIn: parent
        spacing: 22
        Column { Repeater { model: ["日月火水木金土".charAt(face.now.getDay()), "曜", "日"]; Ink { required property string modelData; text: modelData; color: Look.accent; font { family: "Noto Serif CJK JP"; pixelSize: 58; weight: Font.Bold } lineHeight: 66; lineHeightMode: Text.FixedHeight } } }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Ink { text: face.hours + ":" + face.minutes; font { pixelSize: 34; weight: Font.DemiBold } }
            Ink { text: face.day("dddd"); font { pixelSize: 16; weight: Font.DemiBold } }
            Ink { text: (face.now.getMonth() + 1) + "月" + face.now.getDate() + "日"; font { family: "Noto Serif CJK JP"; pixelSize: 18; weight: Font.Bold } }
        }
    }
}
