import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    readonly property var cfg: Plasmoid.configuration
    readonly property string place: cfg.town ? cfg.latitude.toFixed(2) + "," + cfg.longitude.toFixed(2) : ""
    property var now: null
    property var days: []
    property bool failed: false
    readonly property string sky: now ? Lib.sky(now.weather_code) : ""
    onPlaceChanged: { now = null; ask(); }
    Component.onCompleted: ask()
    // Only the rounded place is sent
    function ask() {
        const from = place, at = from.split(",");
        if (!from) return;
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE || from !== card.place) return;
            try { const j = JSON.parse(r.responseText); card.days = j.daily.time.map((d, i) => ({ date: new Date(d + "T12:00"), sky: Lib.sky(j.daily.weather_code[i]), low: j.daily.temperature_2m_min[i], high: j.daily.temperature_2m_max[i] })); card.now = j.current; card.failed = !card.now; } catch (e) { card.failed = true; }
        };
        r.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + at[0] + "&longitude=" + at[1] + "&current=temperature_2m,apparent_temperature,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min&forecast_days=5&timezone=auto");
        r.send();
    }
    function degrees(t) { return (Math.round(cfg.fahrenheit ? t * 1.8 + 32 : t) || 0) + "°"; }
    Timer { running: card.place !== ""; repeat: true; interval: card.failed ? 60000 : 1800000; onTriggered: card.ask() }

    readonly property string degreesNow: now ? degrees(now.temperature_2m) : ""
    Item {
        visible: !!card.now
        width: parent.width
        height: 120
        Kirigami.Icon { visible: !card.cfg.dotted; x: 22; anchors.verticalCenter: parent.verticalCenter; width: 76; height: 76; roundToIconSize: false; source: card.sky ? Lib.icon(card.sky, card.now.is_day) : "" }
        Dots { visible: card.cfg.dotted; x: 26; anchors.verticalCenter: parent.verticalCenter; step: 7; ink: Look.accent; rows: card.sky ? Lib.skies[card.sky === "clear" && !card.now.is_day ? "night" : card.sky].split(" ") : [] }
        Ink { visible: !card.cfg.dotted; x: 114; anchors.verticalCenter: parent.verticalCenter; text: card.degreesNow; font { pixelSize: 58; weight: Font.DemiBold; letterSpacing: -2 } }
        Dots { visible: card.cfg.dotted; x: 114; anchors.verticalCenter: parent.verticalCenter; step: 6; ink: Look.ink; rows: Lib.dots(card.degreesNow) }
        Column {
            anchors { right: parent.right; rightMargin: 24; verticalCenter: parent.verticalCenter }
            spacing: 2
            Ink { anchors.right: parent.right; width: Math.min(implicitWidth, 100); elide: Text.ElideRight; text: card.cfg.town; font { pixelSize: 17; weight: Font.DemiBold } }
            Ink { anchors.right: parent.right; text: card.sky ? Lib.skyNames[card.sky] : ""; opacity: 0.95 }
            Ink { anchors.right: parent.right; text: card.now ? "Feels " + card.degrees(card.now.apparent_temperature) : ""; opacity: 0.95 }
        }
    }
    Row {
        visible: !!card.now && card.cfg.forecast
        x: 15; y: 116
        Repeater {
            model: card.days
            Column {
                id: one
                required property var modelData
                width: 60
                spacing: 3
                Ink { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.locale().toString(one.modelData.date, "ddd"); opacity: 0.95; font { pixelSize: 14; weight: Font.DemiBold } }
                Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 32; height: 32; roundToIconSize: false; source: Lib.icon(one.modelData.sky, true) }
                Ink { anchors.horizontalCenter: parent.horizontalCenter; text: card.degrees(one.modelData.high) + " " + card.degrees(one.modelData.low); font { pixelSize: 14; weight: Font.DemiBold } }
            }
        }
    }
    Ink {
        visible: !card.now
        anchors.centerIn: parent
        horizontalAlignment: Text.AlignHCenter
        text: !card.place ? "Click to choose your town" : card.failed ? "No answer from Open-Meteo\nTrying again in a minute" : "Loading…"
        font { pixelSize: 17; weight: Font.Medium }
    }
    TapHandler { enabled: !card.place; onTapped: Plasmoid.internalAction("configure").trigger() }
}
