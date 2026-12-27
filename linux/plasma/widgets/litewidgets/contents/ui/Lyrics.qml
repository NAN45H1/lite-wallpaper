import QtQuick
import QtQuick.Effects
import org.kde.plasma.plasmoid
import "lib.js" as Lib

Card {
    id: card
    property var lines: []
    property int line: -1
    property string note: ""
    // Without lyrics it steps back after a moment, but stays to be moved while the desktop is edited
    opacity: lines.length || away.running || Plasmoid.containment?.corona?.editMode ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 400 } }
    Timer { id: away; interval: 5000; running: true }
    onNoteChanged: away.restart()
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

    Item {
        id: fade
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0.04; color: "transparent" } GradientStop { position: 0.32; color: "white" } GradientStop { position: 0.68; color: "white" } GradientStop { position: 0.96; color: "transparent" } } }
    }
    ListView {
        visible: card.lines.length > 0
        anchors { fill: parent; margins: 6; leftMargin: 24; rightMargin: 24 }
        clip: true
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(width * 2, height * 2)       // Sharp when the widget is made larger
        layer.effect: MultiEffect { maskEnabled: true; maskSource: fade; maskThresholdMin: 0; maskSpreadAtMin: 1 }
        interactive: false
        model: card.lines
        currentIndex: Math.max(0, card.line)
        preferredHighlightBegin: height / 2 - 26
        preferredHighlightEnd: height / 2 + 26
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 350
        spacing: 10
        delegate: Ink {
            required property int index
            required property var modelData
            readonly property int away: Math.abs(index - card.line)
            width: ListView.view.width
            // A line that is cut off at the edge is not shown
            readonly property bool whole: y >= ListView.view.contentY - 1 && y + height <= ListView.view.contentY + ListView.view.height + 1
            horizontalAlignment: Plasmoid.configuration.lyricsCentred ? Text.AlignHCenter : Text.AlignLeft
            wrapMode: Text.Wrap
            text: modelData.words || "♪"
            color: away ? Look.ink : Look.accent
            opacity: away === 0 ? 1 : !whole ? 0 : away === 1 ? 0.9 : away === 2 ? 0.6 : 0
            font { pixelSize: Plasmoid.configuration.lyricsSize; weight: Font.DemiBold }
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }
    }
    Ink { visible: card.lines.length === 0; anchors.centerIn: parent; text: card.note; opacity: 0.85; font { pixelSize: 17; weight: Font.Medium } }
}
