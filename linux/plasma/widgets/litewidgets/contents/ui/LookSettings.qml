import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as Quick

KCM.SimpleKCM {
    Kirigami.FormLayout {
        QQC2.Label { text: "Changes every Lite widget at once, as you choose." }
        Flow {
            Kirigami.FormData.label: "Start from:"
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Repeater { model: Look.presets; QQC2.Button { required property var modelData; required property int index; text: modelData[0]; onClicked: Look.use(index) } }
        }
        component Slide: RowLayout {
            property alias from: slider.from
            property alias to: slider.to
            property alias value: slider.value
            property string unit: "%"
            signal moved(int value)
            QQC2.Slider { id: slider; to: 100; stepSize: 1; implicitWidth: 220; onMoved: parent.moved(value) }
            QQC2.Label { text: Math.round(slider.value) + parent.unit }
        }
        Slide { Kirigami.FormData.label: "Blur:"; value: Look.blur; onMoved: v => Look.put("blur", v) }
        Slide { Kirigami.FormData.label: "Glass strength:"; value: Look.shade; onMoved: v => Look.put("shade", v) }
        Slide { Kirigami.FormData.label: "Round corners:"; to: 60; unit: ""; value: Look.corners; onMoved: v => Look.put("corners", v) }
        QQC2.CheckBox { text: "Thin edge"; checked: Look.edge; onToggled: Look.put("edge", checked) }
        QQC2.CheckBox { text: "Shadow behind text"; checked: Look.shadow; onToggled: Look.put("shadow", checked) }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Big letters:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "Bold", value: "bold" }, { text: "Normal", value: "plain" }, { text: "Thin", value: "thin" }]
            currentIndex: model.findIndex(m => m.value === Look.thickness)
            onActivated: Look.put("thickness", currentValue)
        }
        Quick.ColorButton { Kirigami.FormData.label: "Glass colour:"; color: Look.tint; onAccepted: c => Look.put("tint", c) }
        Quick.ColorButton { Kirigami.FormData.label: "Text colour:"; color: Look.inkSet; onAccepted: c => Look.put("ink", c) }
        Quick.ColorButton { Kirigami.FormData.label: "Big letters and rings:"; color: Look.accentSet; onAccepted: c => Look.put("accent", c) }
        Quick.ColorButton { Kirigami.FormData.label: "Highlight colour:"; color: Look.highlightSet; onAccepted: c => Look.put("highlight", c) }
        QQC2.CheckBox { text: "Today is a daisy in the calendar"; checked: Look.daisy; onToggled: Look.put("daisy", checked) }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Font:"
            implicitWidth: 260
            model: Qt.fontFamilies()
            currentIndex: model.indexOf(Look.font)
            onActivated: Look.put("font", currentText)
        }
    }
}
