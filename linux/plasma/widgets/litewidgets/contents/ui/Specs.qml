import QtQuick
import QtQuick.Window
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as P5
import "lib.js" as Lib

Card {
    id: card
    readonly property string output: Screen.name
    property string screen: ""
    property var chips: []
    // KDE's sensors only number the processor and the graphics
    P5.DataSource { engine: "executable"; connectedSources: ["sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -1; lspci | sed -nE 's/^\\S+ (VGA|3D|Display)[^:]*: //p' | head -1"]; onNewData: (name, data) => { disconnectSource(name); card.chips = data.stdout.split("\n").map(Lib.chip); } }
    P5.DataSource { engine: "executable"; connectedSources: ["kscreen-doctor -j"]; onNewData: (name, data) => { disconnectSource(name); card.screen = Lib.screen(data.stdout, card.output); } }
    component Line: Item {
        id: line
        property string name
        property string sensor
        property var write: v => String(v)
        property string words: value.status === Sensors.Sensor.Ready && value.value !== undefined ? write(value.value) : ""
        width: parent.width; height: 27; visible: words !== ""
        Sensors.Sensor { id: value; sensorId: line.sensor; updateRateLimit: 60000 }
        Ink { text: line.name; opacity: 0.85; font { pixelSize: 15; weight: Font.DemiBold } }
        Ink { x: 96; width: parent.width - x; elide: Text.ElideRight; text: line.words; font { pixelSize: 15; weight: Font.DemiBold } }
    }
    Column {
        anchors { left: parent.left; right: parent.right; margins: 22; verticalCenter: parent.verticalCenter }
        Line { name: "System"; sensor: "os/system/prettyName" }
        Line { name: "Plasma"; sensor: "os/plasma/plasmaVersion" }
        Line { name: "Kernel"; sensor: "os/kernel/version" }
        Line { name: "Processor"; words: card.chips[0] ?? "" }
        Line { name: "Graphics"; words: card.chips[1] ?? "" }
        Line { name: "Memory"; sensor: "memory/physical/total"; write: v => Lib.bytes(v) }
        Line { name: "Screen"; words: card.screen }
        Line { name: "On for"; sensor: "os/system/uptime"; write: v => Lib.lasting(v) }
    }
}
