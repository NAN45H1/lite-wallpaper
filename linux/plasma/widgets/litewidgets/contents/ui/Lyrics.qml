import QtQuick
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    property var lines: []
    property int line: -1
    property string note: ""
    readonly property string song: music.track ? [music.track, music.artist, Math.round(music.length / 1000)].join("\n") : ""
    onSongChanged: { lines = []; line = -1; note = song ? "Looking for the lyrics…" : "Nothing playing"; wait.restart(); }
    Component.onCompleted: { if (!song) note = "Nothing playing"; }
    // Title, artist and length arrive one after another
    Timer { id: wait; interval: 400; onTriggered: if (card.song) card.find(card.song) }

    function get(url, take, fail) {
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => { if (r.readyState !== XMLHttpRequest.DONE) return; if (r.status === 200) { let j; try { j = JSON.parse(r.responseText); } catch (e) { fail(0); return; } take(j); } else fail(r.status); };
        r.open("GET", "https://lrclib.net/api/" + url);
        r.send();
    }
    function find(wanted) {
        const [track, artist, seconds] = wanted.split("\n"), names = "track_name=" + encodeURIComponent(track) + "&artist_name=" + encodeURIComponent(artist);
        const show = text => {
            if (wanted !== card.song) return;
            lines = Lib.lyrics(text);
            note = lines.length ? "" : "No timed lyrics for this song";
            follow();
        };
        const lost = () => { if (wanted === card.song) note = "LRCLIB did not answer"; };
        const search = () => { if (wanted === card.song) get("search?" + names, all => show(Lib.closest(all, Number(seconds))), lost); };
        get("get?" + names + "&duration=" + seconds, one => one.syncedLyrics ? show(one.syncedLyrics) : search(), status => status === 404 ? search() : lost());
    }
    // Sleeps until the next line instead of looking all the time
    function follow() {
        const ms = music.now() + Plasmoid.configuration.lyricsShift;
        line = Lib.lineAt(lines, ms);
        next.stop();
        if (music.playing && line + 1 < lines.length) { next.interval = Math.max(20, lines[line + 1].at - ms); next.start(); }
    }
    Timer { id: next; onTriggered: card.follow() }
    Player { id: music; onMoved: card.follow() }
    Connections { target: Plasmoid.configuration; function onLyricsShiftChanged() { card.follow(); } }

    ListView {
        visible: card.lines.length > 0
        anchors { fill: parent; margins: 18 }
        clip: true
        interactive: false
        model: card.lines
        currentIndex: Math.max(0, card.line)
        preferredHighlightBegin: height / 2 - 20
        preferredHighlightEnd: height / 2 + 20
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 350
        spacing: 8
        delegate: Ink {
            required property int index
            required property var modelData
            readonly property bool sung: index === card.line
            width: ListView.view.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: modelData.words || "♪"
            color: sung ? card.accent : "white"
            opacity: sung ? 1 : Math.abs(index - card.line) === 1 ? 0.5 : 0.2
            font { family: Qt.application.font.family; pixelSize: 19; weight: Font.DemiBold }
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }
    }
    Ink { visible: card.lines.length === 0; anchors.centerIn: parent; text: card.note; opacity: 0.8 }
}
