import QtQuick
import QtTest
import "../wallpaper/logic.js" as Logic

TestCase {
    name: "logic"

    function test_fileUrl_special_characters() {
        compare(Logic.fileUrl("/a/mi fondo #1 100%.png"), "file:///a/mi%20fondo%20%231%20100%25.png")
    }

    function test_shouldPause() {
        compare(Logic.shouldPause(false, false), false)
        compare(Logic.shouldPause(true, false), true)
        compare(Logic.shouldPause(false, true), true)
        compare(Logic.shouldPause(true, true), true)
    }

    function test_step_wraps() {
        compare(Logic.step(0, -1, 5), 4)
        compare(Logic.step(4, 1, 5), 0)
        compare(Logic.step(0, 1, 0), 0)
    }
}
