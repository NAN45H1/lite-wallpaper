import QtQuick
import QtMultimedia

// Its own file, so Qt's sound part is only loaded when something plays
Item {
    property alias source: player.source
    property alias volume: out.volume
    MediaPlayer { id: player; loops: MediaPlayer.Infinite; audioOutput: AudioOutput { id: out } onSourceChanged: play() }
}
