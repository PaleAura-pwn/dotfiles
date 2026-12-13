import QtQuick
import QtQuick.Window

// Every folio piece the Mac host runs. main.py finds them by objectName.
QtObject {
    readonly property Window keys: KeySheet {
        objectName: "keys"
    }
}
