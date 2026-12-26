import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page
    property string cfg_card
    property string cfg_clockStyle
    property alias cfg_clock12: twelve.checked
    property int cfg_weekStart
    property alias cfg_fahrenheit: fahrenheit.checked
    property alias cfg_dotted: dotted.checked
    property alias cfg_forecast: forecast.checked
    property alias cfg_buttons: buttons.checked
    property alias cfg_lyricsSize: size.value
    property alias cfg_lyricsCentred: centred.checked
    property var cfg_rings
    property string cfg_town
    property double cfg_latitude
    property double cfg_longitude
    property alias cfg_lyricsShift: shift.value
    readonly property string kind: Plasmoid.pluginName.split(".").pop()
    property var towns: []
    property string note: ""
    function search() {
        towns = []; note = "Searching…";
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE) return;
            try { page.towns = JSON.parse(r.responseText).results ?? []; page.note = page.towns.length ? "" : "No town of that name"; } catch (e) { page.note = "Open-Meteo did not answer"; }
        };
        r.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=6&language=en&name=" + encodeURIComponent(name.text.trim()));
        r.send();
    }

    Kirigami.FormLayout {
        component Choice: QQC2.ComboBox {
            property string now
            signal chosen(var value)
            textRole: "text"; valueRole: "value"
            currentIndex: model.findIndex(m => String(m.value) === now)
            onActivated: chosen(currentValue)
        }
        Choice { Kirigami.FormData.label: "Glass behind it:"; now: page.cfg_card; onChosen: v => page.cfg_card = v; model: [{ text: "Automatic", value: "" }, { text: "Always", value: "on" }, { text: "Never", value: "off" }] }

        Choice { visible: page.kind === "dayclock"; Kirigami.FormData.label: "Style:"; now: page.cfg_clockStyle; onChosen: v => page.cfg_clockStyle = v; model: [{ text: "Big weekday", value: "day" }, { text: "Big time", value: "time" }, { text: "Hours and minutes apart", value: "split" }, { text: "Classic letters", value: "serif" }] }
        QQC2.CheckBox { id: twelve; visible: page.kind === "dayclock"; text: "12-hour clock" }

        Choice { visible: page.kind === "calendar"; Kirigami.FormData.label: "Week starts on:"; now: String(page.cfg_weekStart); onChosen: v => page.cfg_weekStart = v; model: [{ text: "As in your language", value: -1 }, { text: "Monday", value: 1 }, { text: "Sunday", value: 0 }] }

        QQC2.CheckBox { id: buttons; visible: page.kind === "music"; text: "Show the buttons" }

        QQC2.SpinBox { id: size; visible: page.kind === "lyrics"; Kirigami.FormData.label: "Text size:"; from: 14; to: 40 }
        QQC2.CheckBox { id: centred; visible: page.kind === "lyrics"; text: "Centred" }
        QQC2.SpinBox { id: shift; visible: page.kind === "lyrics"; Kirigami.FormData.label: "Show lyrics earlier by (ms):"; from: -5000; to: 5000; stepSize: 100 }

        Repeater {
            model: page.kind === "rings" ? [["cpu", "Processor"], ["ram", "Memory"], ["gpu", "Graphics"], ["temp", "Processor heat"], ["disk", "Disk"]] : []
            QQC2.CheckBox {
                required property var modelData
                text: modelData[1]
                checked: page.cfg_rings.includes(modelData[0])
                enabled: !checked || page.cfg_rings.length > 1
                onToggled: page.cfg_rings = ["cpu", "ram", "gpu", "temp", "disk"].filter(k => k === modelData[0] ? checked : page.cfg_rings.includes(k))
            }
        }

        QQC2.CheckBox { id: forecast; visible: page.kind === "weather"; text: "Show the next days" }
        QQC2.CheckBox { id: dotted; visible: page.kind === "weather"; text: "Made of dots" }
        QQC2.CheckBox { id: fahrenheit; visible: page.kind === "weather"; text: "Fahrenheit" }
        QQC2.Label { visible: page.kind === "weather"; Kirigami.FormData.label: "Town:"; text: page.cfg_town || "Not chosen yet" }
        RowLayout {
            visible: page.kind === "weather"
            // Enter must not reach the window, which would close
            QQC2.TextField { id: name; placeholderText: "Name of your town"; Keys.onReturnPressed: go.click(); Keys.onEnterPressed: go.click() }
            QQC2.Button { id: go; text: "Search"; enabled: name.text.trim() !== ""; onClicked: page.search() }
        }
        QQC2.Label { visible: text !== ""; text: page.note }
        Repeater {
            model: page.towns
            QQC2.Button {
                required property var modelData
                text: [modelData.name, modelData.admin1, modelData.country].filter(x => x).join(", ")
                onClicked: { page.cfg_town = modelData.name; page.cfg_latitude = modelData.latitude; page.cfg_longitude = modelData.longitude; page.towns = []; }
            }
        }
    }
}
