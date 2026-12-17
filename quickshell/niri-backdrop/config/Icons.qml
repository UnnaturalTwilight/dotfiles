// Icons.qml
pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    function resolveIcon(iconName) {
        return Quickshell.env("XDG_CONFIG_HOME") + "/assets/Icons/" + iconName + ".svg";
    }

    final readonly property list<string> battery: [
        "battery/full",     //  0
        "battery/90",       //  1
        "battery/80",       //  2
        "battery/70",       //  3
        "battery/60",       //  4
        "battery/50",       //  5
        "battery/40",       //  6
        "battery/30",       //  7
        "battery/20",       //  8
        "battery/10",       //  9
        "battery/outline",  // 10
        "battery/charging", // 11
        "battery/unknown"   // 12
    ]

    function getBatteryIcon(level, charging = false) {
        if (charging) { return battery[11] }
        if (!level) { return battery[12] }
        return battery[Math.round(10 - (level * 10))]
    }
}
