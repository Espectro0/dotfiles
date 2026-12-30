// Bottom carousel to choose the wallpaper. Toggle: qs ipc call wallpaper toggle
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

Scope {
    id: root

    required property var wallpaper    // Wallpaper.qml instance
    property bool open: false
    property bool loading: false
    property var items: []
    property var screen: null

    function toggle() {
        if (open) { open = false; return }
        const name = Hyprland.focusedMonitor?.name
        screen = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0]
        loading = true
        items = []
        open = true
        listProc.running = true    // re-read the folder every time
    }

    function choose(path) {
        applyProc.command = [wallpaper.script, "apply", path]
        applyProc.running = true
        open = false
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { root.toggle() }
    }

    Process {
        id: listProc
        command: [root.wallpaper.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.items = JSON.parse(this.text) } catch (e) { root.items = [] }
                root.loading = false
            }
        }
    }

    Process {
        id: applyProc
        onExited: root.wallpaper.reload()
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            screen: root.screen
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "wallpaper-picker"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            anchors { bottom: true; left: true; right: true }
            implicitHeight: 420
            color: "transparent"

            // No backdrop: only the thumbnails float over the desktop
            Item {
                id: panel
                width: parent.width
                height: parent.height
                focus: true

                NumberAnimation on opacity { from: 0; to: 1; duration: 220 }

                Keys.onLeftPressed: view.decrementCurrentIndex()
                Keys.onRightPressed: view.incrementCurrentIndex()
                Keys.onEscapePressed: root.open = false
                Keys.onReturnPressed: view.accept()
                Keys.onEnterPressed: view.accept()

                Text {
                    anchors.centerIn: parent
                    visible: root.items.length === 0
                    text: root.loading ? "Cargando…" : "No hay fondos en ~/Pictures/wallpapers"
                    color: "#f2f2f2"; style: Text.Outline; styleColor: "black"
                    font.pixelSize: 16
                }

                Carousel {
                    id: view
                    anchors.fill: parent
                    currentPath: root.wallpaper.item?.path ?? ""
                    model: root.items
                    onChosen: path => root.choose(path)
                }
            }
        }
    }
}
