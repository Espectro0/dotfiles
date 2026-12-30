// Alt+Tab con miniaturas. Atajos globales: quickshell:switcher-{next,prev,commit,cancel}
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Io
import QtQuick

Scope {
    id: root

    property bool open: false
    property bool loading: false
    property bool commitPending: false
    property int steps: 0          // Tabs pulsados (negativo = hacia atrás)
    property int index: 0
    property var items: []         // ventanas, la más reciente primero
    property var screen: null

    function wrap(i) { const n = items.length; return n ? ((i % n) + n) % n : 0 }

    function step(d) {
        if (!open) {
            const name = Hyprland.focusedMonitor?.name
            screen = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0]
            items = []; steps = d; index = 0
            commitPending = false; loading = true; open = true
            Hyprland.refreshToplevels()
            listProc.running = true
        } else if (loading) {
            steps += d
        } else {
            index = wrap(index + d)
        }
    }

    function commit() {
        if (!open) return
        if (loading) { commitPending = true; return }
        const w = items[index]
        open = false
        if (w) { focusTimer.address = w.address; focusTimer.restart() }
    }

    // El salto va después de cerrar: al destruirse la capa, Hyprland devuelve
    // el foco a la ventana anterior y pisaría el cambio.
    Timer {
        id: focusTimer
        property string address: ""
        interval: 60
        onTriggered: Hyprland.dispatch('hl.dsp.focus({ window = "address:' + address + '" })')
    }

    function cancel() { open = false; commitPending = false }

    function loaded(text) {
        let active = {}, list = []
        try { [active, list] = JSON.parse(text) } catch (e) {}
        items = list.filter(w => w.mapped).sort((a, b) => a.focusHistoryID - b.focusHistoryID)
        loading = false
        if (!items.length) { cancel(); return }
        // Sin ventana enfocada (workspace vacío) el primer Tab va a la más reciente
        const onFocused = active.address === items[0].address
        index = wrap(!onFocused && steps > 0 ? steps - 1 : steps)
        if (commitPending) commit()
    }

    Process {
        id: listProc
        command: ["sh", "-c", 'printf "[%s,%s]" "$(hyprctl activewindow -j)" "$(hyprctl clients -j)"']
        stdout: StdioCollector { onStreamFinished: root.loaded(this.text) }
    }

    GlobalShortcut { name: "switcher-next";   onPressed: root.step(1) }
    GlobalShortcut { name: "switcher-prev";   onPressed: root.step(-1) }
    GlobalShortcut { name: "switcher-commit"; onPressed: root.commit() }
    GlobalShortcut { name: "switcher-cancel"; onPressed: root.cancel() }

    LazyLoader {
        active: root.open

        PanelWindow {
            screen: root.screen
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "window-switcher"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            visible: !root.loading

            id: win
            readonly property int cell: 260
            readonly property int gap: 12
            readonly property int columns: Math.max(1, Math.min(root.items.length,
                Math.floor((root.screen.width * 0.9 - 32) / (cell + gap))))
            implicitWidth: columns * (cell + gap) - gap + 32
            implicitHeight: Math.min(grid.implicitHeight + 32, root.screen.height * 0.85)

            Rectangle {
                anchors.fill: parent
                radius: 18
                color: "#e61e1e2e"
                border.color: "#1fffffff"
                focus: true
                clip: true

                Keys.onEscapePressed: root.cancel()
                Keys.onReturnPressed: root.commit()
                Keys.onReleased: event => { if (event.key === Qt.Key_Alt) root.commit() }

                Grid {
                    id: grid
                    x: 16
                    // si no caben todas las filas, desplaza hasta la seleccionada
                    y: {
                        const rowH = 190 + spacing
                        const row = Math.floor(root.index / win.columns)
                        return 16 - Math.max(0, Math.min((row + 1) * rowH - (parent.height - 32),
                                                         implicitHeight - (parent.height - 32)))
                    }
                    columns: win.columns
                    spacing: 12

                    Repeater {
                        model: root.items

                        Rectangle {
                            id: card
                            required property var modelData
                            required property int index
                            readonly property var toplevel: Hyprland.toplevels.values.find(
                                t => "0x" + t.address === modelData.address) ?? null
                            readonly property var entry: DesktopEntries.heuristicLookup(modelData.class)

                            width: 260; height: 190
                            radius: 12
                            color: index === root.index ? "#2ecba6f7" : "#10ffffff"
                            border.width: 2
                            border.color: index === root.index ? "#cba6f7" : "transparent"

                            Item {
                                x: 10; y: 10; width: 240; height: 140
                                ScreencopyView {
                                    id: thumb
                                    anchors.centerIn: parent
                                    captureSource: card.toplevel?.wayland ?? null
                                    constraintSize: Qt.size(240, 140)
                                    live: true
                                }
                                IconImage {
                                    anchors.centerIn: parent
                                    visible: !thumb.hasContent
                                    implicitSize: 64
                                    source: Quickshell.iconPath(card.entry?.icon ?? card.modelData.class, "application-x-executable")
                                }
                            }

                            Row {
                                x: 10; y: 158; spacing: 8
                                IconImage {
                                    implicitSize: 20
                                    source: Quickshell.iconPath(card.entry?.icon ?? card.modelData.class, "application-x-executable")
                                }
                                Text {
                                    width: 212
                                    elide: Text.ElideRight
                                    text: card.modelData.title || card.modelData.class
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: { root.index = card.index; root.commit() }
                            }
                        }
                    }
                }
            }
        }
    }
}
