pragma Singleton
import QtQuick

// folio's Theme.qml without Quickshell: same palette and type, fixed values.
QtObject {
    readonly property color bg: "#0d0d0e"
    readonly property color fg: "#e6e1d5"
    readonly property color dim: "#8b877d"
    readonly property color faint: "#343330"
    readonly property color signal: "#ff4a2b"
    readonly property string mono: "Departure Mono"
    readonly property string serif: "Newsreader"
    function unit(screen): real {
        return screen ? Math.min(1, screen.height / 1440) : 1;
    }
    function small(screen): int {
        return !screen || screen.height >= 1300 ? 22 : 11;
    }
}
