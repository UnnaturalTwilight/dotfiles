// Devices.qml
pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import QtQuick

import qs.config

Singleton {
    id: root

    readonly property alias bluetooth: bluetoothModel.values

    ScriptModel {
        id: bluetoothModel
        values: [...Bluetooth.defaultAdapter.devices.values].map(d => deviceComp.createObject(null, {
            name: d.name || d.deviceName,
            identifier: d.deviceName || "!",
            type: d.icon || "bluetooth",
            icon: root.jsonData?.[d.name]?.icon ?? { svg: root.getTypeIcon(d.icon || "bluetooth"), size: 80 },
            sort: (root.jsonData?.[d.name]?.sort ?? 0)
                + (d.connected ? 10 : 0)
                + (d.paired ? 5 : 0)
                + (d.name ? 3 : 0)
                + (d.deviceName ? 1 : 0),
            bluetooth: d,
            battery: {
                available: d.batteryAvailable ?? false,
                charging: false,
                level: d.battery ?? 0.0,
                icon: Icons.getBatteryIcon(d.battery)
            }
        })).sort((a, b) => b.sort - a.sort)
    }

    function getDevice(props) {
        let dev = jsonData?.[props.name];
        if (!dev) { dev = {}; }
        dev.identifier = props.identifier;
        dev.name = props.name;
        dev.type = props.type ?? "unknown";
        if (!dev.icon) { dev.icon = { svg: getTypeIcon(props.type), size: 80 } }
        dev.bluetooth = Bluetooth.defaultAdapter.devices.values.find(d => d.address === props.mac) || null;
        dev.battery = {
            available: dev?.bluetooth?.batteryAvailable ?? false,
            charging: false,
            level: dev?.bluetooth?.battery ?? 0.0,
            icon: Icons.getBatteryIcon(dev?.bluetooth?.battery)
        };
        return deviceComp.createObject(null, dev);
    }

    function getTypeIcon(type = "unknown") {
        switch (type) {
            case "headphones":
            case "audio-headset":
                return "devices/headphones";
            case "earbuds":
                return "devices/earbuds";
            case "keyboard":
            case "input-keyboard":
                return "devices/keyboard";
            case "phone":
                return "devices/phone";
            case "bluetooth":
                return "network/bluetooth";
        }
        return "unknown"; // Last Resort
    }

    readonly property var jsonData: JSON.parse(jsonFile.text())

    FileView {
      id: jsonFile
      path: Qt.resolvedUrl("../../config/devices.json")

      watchChanges: true
      onFileChanged: reload()
      blockLoading: true
    }

    Component {
        id: deviceComp
        DeviceData {}
    }
}
