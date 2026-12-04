// Desktop widgets — drawn on the "bottom" layer: above the wallpaper, below windows.
// Click-through (no input). Layout: clock top-center, weather top-left,
// calendar top-right, GitHub bottom-left. Data: scripts/*.py
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects

ShellRoot {
    id: root

    // ---- Look ----
    readonly property color fg: "#f2f2f2"
    readonly property color dim: "#f0f0f0"
    readonly property color faint: "#dcdcdc"
    readonly property string sans: "Noto Sans"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property int barGap: 52          // space left for waybar
    readonly property int edge: 44            // distance from screen edges

    // ---- Data ----
    property var weather: ({ ok: false })
    property var github: ({ ok: false })
    readonly property string scripts: Quickshell.env("HOME") + "/.config/quickshell/scripts/"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Process {
        id: weatherProc
        command: [root.scripts + "weather.py"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { root.weather = JSON.parse(this.text) } catch (e) {} } }
    }
    Timer { interval: 15 * 60 * 1000; running: true; repeat: true; onTriggered: weatherProc.running = true }

    Process {
        id: githubProc
        command: [root.scripts + "github.py"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { root.github = JSON.parse(this.text) } catch (e) {} } }
    }
    Timer { interval: 30 * 60 * 1000; running: true; repeat: true; onTriggered: githubProc.running = true }

    // Small letter-spaced section title, like "WEATHER · CITY"
    component Caption: Text {
        color: root.faint
        font.family: root.mono
        font.pixelSize: 11
        font.weight: Font.Bold
        font.letterSpacing: 2
        font.capitalization: Font.AllUppercase
    }

    // Soft shadow so text stays readable on light wallpapers
    component Shadowed: Item {
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: 0.6
            shadowBlur: 0.6
            blurMax: 32
            shadowScale: 1.02
            shadowVerticalOffset: 2
            shadowHorizontalOffset: 0
        }
    }

    // Frosted card drawn behind a widget (Hyprland blurs it: layer rule "desktop-widgets")
    component Backdrop: Rectangle {
        required property Item target
        readonly property int padX: 22
        readonly property int padY: 18
        x: target.x - padX; y: target.y - padY
        width: target.width + 2 * padX; height: target.height + 2 * padY
        visible: target.visible
        radius: 18
        color: Qt.rgba(0.07, 0.07, 0.10, 0.2)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        border.width: 1
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "desktop-widgets"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            mask: Region {}          // click-through

            Backdrop { target: clockBox }
            Backdrop { target: weatherBox }
            Backdrop { target: cal }
            Backdrop { target: ghBox }

            // ================= Clock (top center) =================
            Shadowed {
                id: clockBox
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.barGap + 24
                width: clockCol.implicitWidth; height: clockCol.implicitHeight

                ColumnLayout {
                    id: clockCol
                    spacing: -14
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, "dddd d MMMM")
                        color: root.fg
                        font.family: root.sans
                        font.pixelSize: 24
                        font.weight: Font.Medium
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: root.fg
                        font.family: root.sans
                        font.pixelSize: 124
                        font.weight: Font.Bold
                    }
                }
            }

            // ================= Weather (top left) =================
            Shadowed {
                id: weatherBox
                x: root.edge
                y: root.barGap + 24
                width: 330; height: weatherCol.implicitHeight
                visible: root.weather.ok === true

                ColumnLayout {
                    id: weatherCol
                    width: parent.width
                    spacing: 8

                    Caption { text: "Weather · " + (root.weather.city || "") }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.faint; opacity: 0.35 }

                    RowLayout {
                        spacing: 14
                        Text {
                            text: (root.weather.temp ?? "") + "°"
                            color: root.fg
                            font.family: root.sans
                            font.pixelSize: 54
                            font.weight: Font.Bold
                        }
                        ColumnLayout {
                            spacing: 0
                            Text { text: root.weather.text || ""; color: root.fg; font.family: root.sans; font.pixelSize: 17 }
                            Text {
                                text: "Feels " + root.weather.feels + "° · Humidity " + root.weather.humidity + "%"
                                color: root.dim; font.family: root.sans; font.pixelSize: 12
                            }
                        }
                        Item { Layout.fillWidth: true }
                        Text { text: root.weather.icon || ""; color: root.fg; font.family: root.mono; font.pixelSize: 34 }
                    }

                    RowLayout {
                        spacing: 26
                        Repeater {
                            model: root.weather.days || []
                            ColumnLayout {
                                required property var modelData
                                spacing: 2
                                Text { text: modelData.name; color: root.faint; font.family: root.sans; font.pixelSize: 12 }
                                Text {
                                    text: modelData.icon + "  " + modelData.max + "°"
                                    color: root.dim; font.family: root.mono; font.pixelSize: 13
                                }
                            }
                        }
                    }
                }
            }

            // ================= Calendar (top right) =================
            Shadowed {
                id: cal
                anchors.right: parent.right
                anchors.rightMargin: root.edge
                y: root.barGap + 24
                width: 300; height: calCol.implicitHeight

                // Monday-first month grid
                readonly property var now: clock.date
                readonly property int year: now.getFullYear()
                readonly property int month: now.getMonth()
                readonly property int lead: (new Date(year, month, 1).getDay() + 6) % 7
                readonly property int days: new Date(year, month + 1, 0).getDate()

                ColumnLayout {
                    id: calCol
                    width: parent.width
                    spacing: 8

                    Caption { text: Qt.formatDateTime(cal.now, "MMMM yyyy") }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.faint; opacity: 0.35 }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        rowSpacing: 6
                        columnSpacing: 0

                        Repeater {
                            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                            Text {
                                required property string modelData
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: root.faint; font.family: root.sans; font.pixelSize: 12
                            }
                        }
                        Repeater {
                            model: cal.lead + cal.days
                            Item {
                                required property int index
                                readonly property int day: index - cal.lead + 1
                                readonly property bool today: day === cal.now.getDate()
                                Layout.fillWidth: true
                                implicitHeight: 28
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 28; height: 28; radius: 14
                                    color: "transparent"
                                    border.color: root.fg; border.width: 1.5
                                    visible: parent.today
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: parent.day > 0 ? parent.day : ""
                                    color: parent.today ? root.fg : root.dim
                                    font.family: root.sans; font.pixelSize: 14
                                    font.weight: parent.today ? Font.Bold : Font.DemiBold
                                }
                            }
                        }
                    }
                }
            }

            // ================= GitHub (bottom left) =================
            Shadowed {
                id: ghBox
                x: root.edge
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.edge
                width: 440; height: ghCol.implicitHeight
                visible: root.github.ok === true

                ColumnLayout {
                    id: ghCol
                    width: parent.width
                    spacing: 10

                    Caption { text: "GitHub · " + (root.github.login || "") }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.faint; opacity: 0.35 }

                    RowLayout {
                        spacing: 20

                        // Contribution grid: columns = weeks, rows = weekdays
                        Row {
                            spacing: 3
                            Repeater {
                                model: root.github.grid || []
                                Column {
                                    required property var modelData
                                    spacing: 3
                                    Repeater {
                                        model: modelData
                                        Rectangle {
                                            required property int modelData
                                            width: 11; height: 11; radius: 2
                                            color: root.fg
                                            opacity: modelData < 0 ? 0 : [0.12, 0.35, 0.55, 0.78, 1.0][modelData]
                                        }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            spacing: 2
                            RowLayout {
                                spacing: 6
                                Text { text: root.github.total ?? ""; color: root.fg; font.family: root.sans; font.pixelSize: 28; font.weight: Font.Bold }
                                Text { text: "contrib./yr"; color: root.faint; font.family: root.sans; font.pixelSize: 12; Layout.alignment: Qt.AlignBottom; bottomPadding: 5 }
                            }
                            Text { text: "Best " + root.github.best + "d · Now " + root.github.current + "d"; color: root.dim; font.family: root.mono; font.pixelSize: 11 }
                            Text { text: "<b>" + root.github.repos + "</b> repos"; textFormat: Text.StyledText; color: root.dim; font.family: root.sans; font.pixelSize: 13 }
                            Text { text: "<b>" + root.github.stars + "</b> stars"; textFormat: Text.StyledText; color: root.dim; font.family: root.sans; font.pixelSize: 13 }
                            Text { text: "<b>" + root.github.followers + "</b> followers"; textFormat: Text.StyledText; color: root.dim; font.family: root.sans; font.pixelSize: 13 }
                        }
                    }

                    Caption { text: "Recent activity"; font.pixelSize: 10; Layout.topMargin: 4 }
                    Repeater {
                        model: root.github.recent || []
                        RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 10
                            Text { text: modelData.repo; color: root.faint; font.family: root.mono; font.pixelSize: 11; Layout.preferredWidth: 90; elide: Text.ElideRight }
                            Text { text: modelData.msg; color: root.dim; font.family: root.mono; font.pixelSize: 11; Layout.fillWidth: true; elide: Text.ElideRight }
                            Text { text: modelData.ago; color: root.faint; font.family: root.mono; font.pixelSize: 11 }
                        }
                    }
                }
            }
        }
    }
}
