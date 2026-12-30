// Desktop wallpaper on the "background" layer, one window per monitor.
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Io
import QtQuick
import "logic.js" as Logic

Scope {
    id: root

    property var item: null      // { path, name, kind, thumb, display }
    readonly property string script: Quickshell.env("HOME") + "/.config/quickshell/scripts/wallpapers.py"

    function reload() { currentProc.running = true }

    Process {
        id: currentProc
        command: [root.script, "current"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { root.item = JSON.parse(this.text) } catch (e) {} } }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            readonly property var monitor: Hyprland.monitorFor(modelData)
            readonly property bool paused: Logic.shouldPause(UPower.onBattery,
                monitor?.activeWorkspace?.hasFullscreen ?? false)
            readonly property url source: root.item ? Logic.fileUrl(root.item.display) : ""

            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "wallpaper"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "black"
            mask: Region {}

            Loader {
                anchors.fill: parent
                sourceComponent: !root.item ? null
                    : root.item.kind === "video" ? video
                    : root.item.kind === "gif" ? gif : still
            }

            Component {
                id: still
                Image {
                    source: win.source
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Component {
                id: gif
                AnimatedImage {
                    source: win.source
                    fillMode: Image.PreserveAspectCrop
                    paused: win.paused
                }
            }

            Component {
                id: video
                VideoWallpaper {
                    source: win.source
                    paused: win.paused
                }
            }
        }
    }
}
