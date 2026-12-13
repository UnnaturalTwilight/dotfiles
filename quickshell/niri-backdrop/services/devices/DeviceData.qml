// DeviceData.qml
/// Type definition for a known device

import QtQuick
import Quickshell.Bluetooth

QtObject {
    // unique opaque identifier for the device
    property string identifier: "invalid"

    // Display name for the device
    property string name: "Unknown"

    // Device type
    property string type: "unknown"

    // Icon for the device
    property var icon: ({})

    property var battery: ({
        available: false,
        charging: false,
        level: 0.0,
        icon: "unknown"
    })

    property BluetoothDevice bluetooth
    property var data: ({})

    property int sort: 0
}
