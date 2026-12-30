// Wallpaper wheel: thumbnails ride the top arc of a large circle, selected one on top
import QtQuick
import "logic.js" as Logic

PathView {
    id: view

    property string currentPath: ""    // wallpaper in use
    signal chosen(string path)

    readonly property real radius: 900
    readonly property real slot: 16          // degrees between thumbnails
    readonly property real topY: 110         // centre of the selected thumbnail
    // Half of the visible arc, in degrees
    readonly property real half: slot * Math.max(pathItemCount, 1) / 2
    readonly property real dx: radius * Math.sin(half * Math.PI / 180)
    readonly property real endY: topY + radius * (1 - Math.cos(half * Math.PI / 180))

    function accept() {
        if (count > 0) chosen(model[currentIndex].path)
    }

    // Start centered on the wallpaper in use
    function showCurrent() {
        const i = (model ?? []).findIndex(e => e.path === currentPath)
        currentIndex = Math.max(i, 0)
        positionViewAtIndex(currentIndex, PathView.Center)
        spin.restart()
    }

    onCountChanged: Qt.callLater(showCurrent)
    pathItemCount: Math.min(7, count)
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    highlightRangeMode: PathView.StrictlyEnforceRange
    highlightMoveDuration: 380
    snapMode: PathView.SnapToItem

    // Entrance: the whole wheel rolls into place
    transform: Rotation {
        id: wheel
        origin.x: view.width / 2
        origin.y: view.topY + view.radius
    }
    NumberAnimation {
        id: spin
        target: wheel; property: "angle"
        from: -35; to: 0
        duration: 500; easing.type: Easing.OutCubic
    }

    path: Path {
        startX: view.width / 2 - view.dx
        startY: view.endY
        PathAttribute { name: "angle"; value: -view.half }
        PathAttribute { name: "size"; value: 0.65 }
        PathAttribute { name: "depth"; value: 0 }
        PathArc { x: view.width / 2; y: view.topY; radiusX: view.radius; radiusY: view.radius }
        PathAttribute { name: "angle"; value: 0 }
        PathAttribute { name: "size"; value: 1.2 }
        PathAttribute { name: "depth"; value: 10 }
        PathArc { x: view.width / 2 + view.dx; y: view.endY; radiusX: view.radius; radiusY: view.radius }
        PathAttribute { name: "angle"; value: view.half }
        PathAttribute { name: "size"; value: 0.65 }
        PathAttribute { name: "depth"; value: 0 }
    }

    delegate: Image {
        id: card
        required property var modelData
        required property int index
        width: 240; height: 135
        source: Logic.fileUrl(modelData.thumb)
        asynchronous: true
        smooth: true
        rotation: PathView.angle ?? 0
        scale: PathView.size ?? 1
        z: PathView.depth ?? 0

        MouseArea {
            anchors.fill: parent
            onClicked: card.PathView.isCurrentItem ? view.accept() : view.currentIndex = card.index
        }
    }
}
