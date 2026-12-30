// Silent looping video that keeps a frame on screen while paused
import QtQuick
import QtMultimedia

Item {
    id: root
    property url source
    property bool paused: false
    readonly property alias playbackState: player.playbackState

    function sync() { if (paused) player.pause(); else player.play() }
    onPausedChanged: sync()
    Component.onCompleted: sync()

    MediaPlayer {
        id: player
        source: root.source
        videoOutput: output
        loops: MediaPlayer.Infinite
        // no audioOutput: always silent
        onSourceChanged: root.sync()
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
