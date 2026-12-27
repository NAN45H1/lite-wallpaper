import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "lib.js" as Lib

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
    property string cfg_graph
    property string cfg_town
    property double cfg_latitude
    property double cfg_longitude
    property alias cfg_lyricsShift: shift.value
    property string cfg_notePaper
    property alias cfg_noteSize: noteSize.value
    property alias cfg_focusMinutes: work.value
    property alias cfg_breakMinutes: rest.value
    property alias cfg_eventName: eventName.text
    property alias cfg_eventDate: eventDate.text
    property var cfg_habits
    property alias cfg_quotes: quotes.text
    property var cfg_zones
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

        Choice { visible: page.kind === "dayclock"; Kirigami.FormData.label: "Style:"; now: page.cfg_clockStyle; onChosen: v => page.cfg_clockStyle = v; model: [{ text: "Big weekday", value: "day" }, { text: "Big time", value: "time" }, { text: "Hours and minutes apart", value: "split" }, { text: "Classic letters", value: "serif" }, { text: "One line", value: "pill" }, { text: "Flip clock", value: "flip" }, { text: "Hands", value: "dial" }, { text: "Dots", value: "dots" }, { text: "In words", value: "words" }, { text: "Binary", value: "binary" }, { text: "Japanese day", value: "kanji" }] }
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

        Choice { visible: page.kind === "graph"; Kirigami.FormData.label: "Show:"; now: page.cfg_graph; onChosen: v => page.cfg_graph = v; model: [{ text: "Processor", value: "cpu" }, { text: "Memory", value: "ram" }, { text: "Graphics", value: "gpu" }, { text: "Processor heat", value: "temp" }] }

        Choice { visible: page.kind === "note"; Kirigami.FormData.label: "Paper:"; now: page.cfg_notePaper; onChosen: v => page.cfg_notePaper = v; model: [{ text: "Same as the other widgets", value: "" }, { text: "Yellow", value: "#ffe98a" }, { text: "Pink", value: "#ffc4d6" }, { text: "Blue", value: "#bfe0ff" }, { text: "Green", value: "#cdf0b8" }, { text: "White", value: "#fafafa" }] }
        QQC2.SpinBox { id: noteSize; visible: page.kind === "note"; Kirigami.FormData.label: "Text size:"; from: 14; to: 40 }

        QQC2.SpinBox { id: work; visible: page.kind === "focus"; Kirigami.FormData.label: "Minutes of focus:"; from: 1; to: 180 }
        QQC2.SpinBox { id: rest; visible: page.kind === "focus"; Kirigami.FormData.label: "Minutes of break:"; from: 1; to: 60 }

        QQC2.TextField { id: eventName; visible: page.kind === "countdown"; Kirigami.FormData.label: "Name:"; placeholderText: "New Year" }
        QQC2.TextField { id: eventDate; visible: page.kind === "countdown"; Kirigami.FormData.label: "Date:"; placeholderText: "2027-06-30" }
        QQC2.Label { visible: page.kind === "countdown" && eventDate.text !== "" && !Lib.date(eventDate.text); text: "Write it as year-month-day, such as 2027-06-30" }

        QQC2.TextArea {
            visible: page.kind === "habits"; Kirigami.FormData.label: "One habit on each line:"; implicitWidth: 260; implicitHeight: 130
            Component.onCompleted: text = (page.cfg_habits ?? []).join("\n")
            onTextChanged: { const l = [...new Set(text.split("\n").map(t => t.trim()).filter(t => t))]; if (activeFocus) page.cfg_habits = l; }
        }

        QQC2.TextArea {
            visible: page.kind === "world"; Kirigami.FormData.label: "One time zone on each line:"; implicitWidth: 260; implicitHeight: 130
            Component.onCompleted: text = (page.cfg_zones ?? []).join("\n")
            onTextChanged: if (activeFocus) page.cfg_zones = [...new Set(text.split("\n").map(t => t.trim().replace(/ /g, "_")).filter(t => t))].slice(0, 6)
        }
        QQC2.Label { visible: page.kind === "world"; text: "Such as Asia/Ho_Chi_Minh or Europe/Helsinki" }

        QQC2.TextArea { id: quotes; visible: page.kind === "quote"; Kirigami.FormData.label: "Your own quotes, one on each line:"; placeholderText: "Words — Who said it"; implicitWidth: 380; implicitHeight: 160; wrapMode: TextEdit.Wrap }

        QQC2.CheckBox { id: forecast; visible: page.kind === "weather"; text: "Show the next days" }
        QQC2.CheckBox { id: dotted; visible: page.kind === "weather"; text: "Made of dots" }
        QQC2.CheckBox { id: fahrenheit; visible: page.kind === "weather"; text: "Fahrenheit" }
        QQC2.Label { visible: ["weather", "sun"].includes(page.kind); Kirigami.FormData.label: "Town:"; text: page.cfg_town || "Not chosen yet" }
        RowLayout {
            visible: ["weather", "sun"].includes(page.kind)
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
