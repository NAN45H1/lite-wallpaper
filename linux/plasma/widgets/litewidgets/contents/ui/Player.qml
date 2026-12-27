import QtQuick
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.private.mpris as Mpris
import "lib.js" as Lib

// The player that KDE counts as the active one, and where its song is
Item {
    id: root
    readonly property var player: model.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string track: player?.track || own.track || ""
    readonly property string artist: player?.artist || own.artist || ""
    readonly property string art: String(player?.artUrl ?? "") || own.art || ""
    readonly property real length: (player?.length || own.length || 0) / 1000     // Milliseconds, like everything here
    property real base: 0
    property real at: Date.now()
    signal moved()
    function now() { return base + (playing ? Date.now() - at : 0); }
    function take() { base = (player?.position ?? 0) / 1000; at = Date.now(); moved(); }
    function ask() { player?.updatePosition(); }
    // A player that starts with the computer, such as Spotify, may tell KDE that it plays but not what. Then it is asked again.
    property var own: ({})
    P5.DataSource { id: call; engine: "executable"; onNewData: (name, data) => { disconnectSource(name); if (!root.player?.track) root.own = Lib.song(data.stdout); } }
    Timer {
        running: root.playing && !root.player.track; repeat: true; interval: 2000
        onTriggered: if (/^[\w.-]+$/.test(root.player.objectName)) call.connectSource("busctl --user --json=short get-property org.mpris.MediaPlayer2." + root.player.objectName + " /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata # " + Date.now())
    }
    Connections { target: root.player; function onTrackChanged() { root.own = {}; } }
    onPlayerChanged: { own = {}; take(); ask(); }
    onTrackChanged: { take(); ask(); }
    onPlayingChanged: { if (!playing) base += Date.now() - at; at = Date.now(); moved(); ask(); }
    Mpris.Mpris2Model { id: model }
    Connections { target: root.player; function onPositionChanged() { root.take(); } }
    // Players do not always say that they jumped, and the computer may have slept
    Timer { running: root.playing; repeat: true; interval: 10000; onTriggered: root.ask() }
}
