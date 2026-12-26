import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page
    property alias cfg_opacity: shade.value
    property string cfg_accent
    property alias cfg_clock12: twelve.checked
    property alias cfg_fahrenheit: fahrenheit.checked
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
        RowLayout {
            Kirigami.FormData.label: "Colour:"
            Repeater {
                model: [["White", "#ffffff"], ["Red", "#e5484d"], ["Grey", "#a1a1aa"], ["Blue", "#93a8cf"], ["Sand", "#dcc09a"], ["Green", "#8fb996"]]
                QQC2.RadioButton {
                    required property var modelData
                    text: modelData[0]
                    checked: page.cfg_accent === modelData[1]
                    onClicked: page.cfg_accent = modelData[1]
                }
            }
        }
        QQC2.SpinBox { id: shade; visible: page.kind !== "dayclock"; Kirigami.FormData.label: "Card darkness (%):"; from: 0; to: 100; stepSize: 5 }
        QQC2.CheckBox { id: twelve; visible: page.kind === "dayclock"; text: "12-hour clock" }
        QQC2.SpinBox { id: shift; visible: page.kind === "lyrics"; Kirigami.FormData.label: "Show lyrics earlier by (ms):"; from: -5000; to: 5000; stepSize: 100 }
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
