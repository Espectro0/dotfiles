import QtQuick
import QtTest
import QtMultimedia
import "../wallpaper"

TestCase {
    name: "video"
    when: windowShown
    width: 64; height: 36
    visible: true

    Component { id: factory; VideoWallpaper { width: 64; height: 36 } }

    function sample() {
        return "file://" + Qt.resolvedUrl("sample.mp4").toString().replace("file://", "")
    }

    function test_plays_and_pauses() {
        failOnWarning(/TypeError/)
        const v = createTemporaryObject(factory, this, { source: sample(), paused: false })
        verify(v)
        tryCompare(v, "playbackState", MediaPlayer.PlayingState, 5000)
        v.paused = true
        tryCompare(v, "playbackState", MediaPlayer.PausedState, 5000)
        v.paused = false
        tryCompare(v, "playbackState", MediaPlayer.PlayingState, 5000)
    }

    function test_starts_paused() {
        const v = createTemporaryObject(factory, this, { source: sample(), paused: true })
        verify(v)
        wait(500)
        compare(v.playbackState, MediaPlayer.PausedState)
    }
}
