import QtQuick
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    readonly property var cfg: Plasmoid.configuration
    readonly property string place: cfg.town ? cfg.latitude.toFixed(2) + "," + cfg.longitude.toFixed(2) : ""
    property var now: null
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
            try { card.now = JSON.parse(r.responseText).current; card.failed = !card.now; } catch (e) { card.failed = true; }
        };
        r.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + at[0] + "&longitude=" + at[1] + "&current=temperature_2m,apparent_temperature,weather_code,is_day");
        r.send();
    }
    function degrees(t) { return Math.round(cfg.fahrenheit ? t * 1.8 + 32 : t) + "°"; }
    Timer { running: card.place !== ""; repeat: true; interval: card.failed ? 60000 : 1800000; onTriggered: card.ask() }

    Row {
        visible: !!card.now
        anchors.verticalCenter: parent.verticalCenter
        x: 26
        spacing: 24
        Dots { anchors.verticalCenter: parent.verticalCenter; step: 6; ink: card.accent; rows: card.sky ? Lib.skies[card.sky === "clear" && !card.now.is_day ? "night" : card.sky].split(" ") : [] }
        Column {
            spacing: 9
            Dots { step: 6.4; rows: card.now ? Lib.dots(card.degrees(card.now.temperature_2m).replace(/^-0/, "0")) : [] }
            Ink { text: card.sky ? Lib.skyNames[card.sky].toUpperCase() + " · FEELS " + card.degrees(card.now.apparent_temperature) : ""; font.pixelSize: 11 }
            Ink { text: card.cfg.town; width: 170; elide: Text.ElideRight; opacity: 0.7; font.pixelSize: 11 }
        }
    }
    Ink {
        visible: !card.now
        anchors.centerIn: parent
        horizontalAlignment: Text.AlignHCenter
        text: !card.place ? "Click to choose your town" : card.failed ? "No answer from Open-Meteo\nTrying again in a minute" : "Loading…"
    }
    TapHandler { enabled: !card.place; onTapped: Plasmoid.internalAction("configure").trigger() }
}
