pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import FolioMac

// folio's KeySheet, ported from a Wayland PanelWindow to a plain Qt window.
// main.py sizes it to the screen under the pointer and floats it above everything.
Window {
    id: sheet
    title: "folio-keys"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    readonly property real u: Theme.unit(screen)
    property real shown: ShellState.keys ? 1 : 0
    readonly property var parts: [
        {
            name: "anywhere",
            rows: [["alt q", "A terminal"], ["alt c", "Close the window"], ["alt h j k l", "Look west, south, north, east"], ["alt shift h j k l", "Trade places that way"], ["alt m", "Afterglow"], ["alt f", "Fill the screen"], ["alt v", "Float it, in the middle"], ["alt s", "Turn the split"], ["alt r", "Turn the desk a quarter"], ["alt e", "Even the desk out"], ["ctrl 1 – 9", "Go to that desk"], ["alt drag", "Move a window; right drag to resize"], ["alt /", "This sheet"]]
        },
        {
            name: "the terminal",
            rows: [["ctrl h j k l", "The next pane, or nvim split"], ["alt y", "Files"], ["alt 1 – 9", "That tmux window, made if it isn't there"], ["ctrl space", "Then any key on the right"]]
        },
        {
            name: "after ctrl space",
            rows: [["|   -", "Split across, split down"], ["c", "A new window"], ["x", "Close the pane"], ["z", "Fill with the pane"], ["h j k l", "Grow it that way, shifted"], ["<   >", "Move the window left, right"], ["w", "Every window"], ["o", "Sessions"], ["l", "The last session"], ["h   v   N   j", "The home, vim, notes, java desk"], ["s", "A scratch shell, and back"], ["n", "Notes"], ["g   e", "Lazygit, files"], ["b   f", "Btop, fastfetch"], ["ctrl s   ctrl r", "Keep the sessions, bring them back"], ["r", "Read the config again"]]
        },
        {
            name: "the top line",
            rows: [["click a desk", "Go there"], ["click the song", "Pause or play; right click for the next"], ["click the volume", "Mute; scroll for louder, quieter"], ["click wifi", "Wi-Fi, Bluetooth, settings"], ["click the battery", "Time left"]]
        }
    ]
    color: "transparent"
    visible: shown > 0
    Behavior on shown {
        NumberAnimation {
            duration: 170
            easing.type: Easing.OutCubic
        }
    }
    onVisibleChanged: {
        if (visible)
            catcher.forceActiveFocus();
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        opacity: 0.96 * sheet.shown
    }
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.keys = false
    }
    Item {
        id: catcher
        focus: true
        Keys.onPressed: event => {
            ShellState.keys = false;
            event.accepted = true;
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.height * 0.11 + (1 - sheet.shown) * 24 * sheet.u
        opacity: sheet.shown
        spacing: 110 * sheet.u
        Repeater {
            model: [sheet.parts.slice(0, 2), sheet.parts.slice(2)]
            Column {
                id: side
                required property var modelData
                spacing: 34 * sheet.u
                Repeater {
                    model: side.modelData
                    Column {
                        id: part
                        required property var modelData
                        spacing: 4 * sheet.u
                        Row {
                            spacing: 22 * sheet.u
                            Item {
                                width: 330 * sheet.u
                                height: 1
                            }
                            Text {
                                text: part.modelData.name.charAt(0).toUpperCase() + part.modelData.name.slice(1)
                                color: Theme.fg
                                bottomPadding: 6 * sheet.u
                                font {
                                    family: Theme.serif
                                    pixelSize: 40 * sheet.u
                                    italic: true
                                }
                            }
                        }
                        Repeater {
                            model: part.modelData.rows
                            Row {
                                id: row
                                required property var modelData
                                spacing: 22 * sheet.u
                                Item {
                                    width: 330 * sheet.u
                                    height: does.height
                                    Small {
                                        anchors.right: parent.right
                                        anchors.baseline: parent.top
                                        anchors.baselineOffset: does.baselineOffset
                                        screen: sheet.screen
                                        text: row.modelData[0]
                                    }
                                }
                                Text {
                                    id: does
                                    text: row.modelData[1]
                                    color: Theme.dim
                                    font {
                                        family: Theme.serif
                                        pixelSize: 30 * sheet.u
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
