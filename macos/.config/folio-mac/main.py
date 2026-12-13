"""folio-mac: runs folio's QML on macOS, standing in for Quickshell.

Loads qml/shell.qml, exposes ShellState to QML (import FolioMac) and listens on a
Unix socket for commands from `folioctl` (e.g. `folioctl keys` toggles the sheet).
Runs as a menu-bar-less accessory app, so it has no Dock icon and never takes the
menu bar.
"""

import os
import sys
from pathlib import Path

import objc
from AppKit import (
    NSApplication,
    NSApplicationActivationPolicyAccessory,
    NSPopUpMenuWindowLevel,
    NSWindowCollectionBehaviorCanJoinAllSpaces,
    NSWindowCollectionBehaviorFullScreenAuxiliary,
    NSWindowCollectionBehaviorIgnoresCycle,
    NSWindowCollectionBehaviorStationary,
    NSWorkspace,
)
from PySide6.QtCore import Property, QObject, Signal
from PySide6.QtGui import QCursor, QGuiApplication
from PySide6.QtNetwork import QLocalServer
from PySide6.QtQml import QQmlApplicationEngine, qmlRegisterSingletonInstance
from PySide6.QtQuick import QQuickWindow

HERE = Path(__file__).resolve().parent
STATE = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local/state")) / "folio-mac"
SOCKET = STATE / "folio.sock"


class ShellState(QObject):
    """The Mac side of folio's ShellState.qml: which overlays are open."""

    keysChanged = Signal()

    def __init__(self):
        super().__init__()
        self._keys = False

    def _get_keys(self):
        return self._keys

    def _set_keys(self, value):
        value = bool(value)
        if value != self._keys:
            self._keys = value
            self.keysChanged.emit()

    keys = Property(bool, _get_keys, _set_keys, notify=keysChanged)


def float_above_everything(window):
    """Make a Qt window behave like a layer-shell overlay: every Space, above the bars."""
    ns_window = objc.objc_object(c_void_p=int(window.winId())).window()
    ns_window.setLevel_(NSPopUpMenuWindowLevel)
    ns_window.setCollectionBehavior_(
        NSWindowCollectionBehaviorCanJoinAllSpaces
        | NSWindowCollectionBehaviorFullScreenAuxiliary
        | NSWindowCollectionBehaviorStationary
        | NSWindowCollectionBehaviorIgnoresCycle
    )
    ns_window.setHasShadow_(False)


class Overlay:
    """Opens a full-screen folio window on the screen under the pointer, and gives
    keyboard focus back to whatever app had it when the window closes."""

    def __init__(self, window, state, prop):
        self.window = window
        self.previous = None
        self.state = state
        self.prop = prop
        getattr(state, prop + "Changed").connect(self.changed)
        window.visibleChanged.connect(self.visible_changed)

    def changed(self):
        ns_app = NSApplication.sharedApplication()
        if getattr(self.state, self.prop):
            self.previous = NSWorkspace.sharedWorkspace().frontmostApplication()
            screen = QGuiApplication.screenAt(QCursor.pos()) or QGuiApplication.primaryScreen()
            self.window.setScreen(screen)
            self.window.setGeometry(screen.geometry())
            ns_app.activateIgnoringOtherApps_(True)
        elif self.previous is not None:
            self.previous.activateWithOptions_(0)
            self.previous = None

    def visible_changed(self, visible):
        if visible:
            float_above_everything(self.window)
            self.window.requestActivate()


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("folio")
    app.setQuitOnLastWindowClosed(False)
    NSApplication.sharedApplication().setActivationPolicy_(NSApplicationActivationPolicyAccessory)

    state = ShellState()
    qmlRegisterSingletonInstance(ShellState, "FolioMac", 1, 0, "ShellState", state)

    engine = QQmlApplicationEngine()
    engine.load(HERE / "qml" / "shell.qml")
    if not engine.rootObjects():
        sys.exit("folio-mac: shell.qml failed to load")
    shell = engine.rootObjects()[0]
    overlays = [Overlay(shell.findChild(QQuickWindow, "keys"), state, "keys")]

    STATE.mkdir(parents=True, exist_ok=True)
    QLocalServer.removeServer(str(SOCKET))
    server = QLocalServer()
    if not server.listen(str(SOCKET)):
        sys.exit(f"folio-mac: can't listen on {SOCKET}: {server.errorString()}")

    def command(line):
        word, _, arg = line.strip().partition(" ")
        if word == "keys":
            state.keys = {"on": True, "off": False}.get(arg, not state.keys)
        elif word == "quit":
            app.quit()
        else:
            print(f"folio-mac: unknown command {line!r}", file=sys.stderr)

    def connection():
        client = server.nextPendingConnection()

        def read():
            while client.canReadLine():
                command(bytes(client.readLine()).decode())

        client.readyRead.connect(read)
        client.disconnected.connect(client.deleteLater)
        read()  # nc may have written and gone before readyRead was connected

    server.newConnection.connect(connection)
    app.overlays = overlays  # keep alive
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
