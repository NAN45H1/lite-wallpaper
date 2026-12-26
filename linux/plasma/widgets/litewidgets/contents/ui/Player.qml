import QtQuick
import org.kde.plasma.private.mpris as Mpris

// The player that KDE counts as the active one, and where its song is
Item {
    id: root
    readonly property var player: model.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string track: player?.track ?? ""
    readonly property string artist: player?.artist ?? ""
    readonly property real length: (player?.length ?? 0) / 1000     // Milliseconds, like everything here
    property real base: 0
    property real at: Date.now()
    signal moved()
    function now() { return base + (playing ? Date.now() - at : 0); }
    function take() { base = (player?.position ?? 0) / 1000; at = Date.now(); moved(); }
    function ask() { player?.updatePosition(); }
    onPlayerChanged: { take(); ask(); }
    onTrackChanged: { take(); ask(); }
    onPlayingChanged: { if (!playing) base += Date.now() - at; at = Date.now(); moved(); ask(); }
    Mpris.Mpris2Model { id: model }
    Connections { target: root.player; function onPositionChanged() { root.take(); } }
    // Players do not always say that they jumped, and the computer may have slept
    Timer { running: root.playing; repeat: true; interval: 10000; onTriggered: root.ask() }
}
