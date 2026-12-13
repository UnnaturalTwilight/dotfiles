// Clipboard.qml
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string value: Quickshell.clipboardText

    function copy(text) {
        Quickshell.clipboardText = text;
    }
}
