// SvgIcon.qml
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import QtQuick.Controls.impl

IconLabel {
    id: root

    property string iconName: "unknown"
    property string source: Quickshell.env("XDG_CONFIG_HOME") + "/assets/Icons/" + iconName + ".svg"

    property int size: 24
    property color colour: "white"

    width: size
    height: size

    icon {
        source: source
        height: height
        width: width
    }

    defaultIconColor: root.colour
    opacity: root.enabled ? 1 : 0.6

    Behavior on opacity {
        NumberAnimation {
            duration: 250
            easing.type: Easing.Linear
        }
    }
}
