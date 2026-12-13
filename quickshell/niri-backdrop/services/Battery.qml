// Battery.qml
pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    readonly property var displayDevice: UPower.displayDevice
    readonly property bool ready: UPower.displayDevice?.ready ?? false
    readonly property var devices: UPower.devices

    readonly property real value: UPower.displayDevice?.percentage ?? 0.0;
    readonly property var state: UPower.displayDevice?.state ?? UPowerDeviceState.Unknown
    readonly property real watts: UPower.displayDevice?.changeRate ?? 0.0
    readonly property bool charging: state === UPowerDeviceState.Charging

    readonly property string powerProfile: PowerProfile.toString(PowerProfiles.profile)

    function setPowerProfile(profile: string): void {
        console.log("[UPower] Setting power profile:", profile);
        switch (profile) {
            case "PowerSaver":
                PowerProfiles.profile = PowerProfile.PowerSaver;
                break;
            case "Balanced":
                PowerProfiles.profile = PowerProfile.Balanced;
                break;
            case "Performance":
                PowerProfiles.profile = PowerProfile.Performance;
                break;
            default:
                console.warn("[UPower] Unknown power profile: " + profile);
                PowerProfiles.profile = PowerProfile.Balanced;
        }
    }

    readonly property string approxTime: {
        if (state === UPowerDeviceState.FullyCharged || value >= 0.999) {
            return qsTr("Fully charged");
        } else if (state === UPowerDeviceState.Discharging) {
            if (UPower.displayDevice?.timeToEmpty > 0) {
                return qsTr("%1 remaining").arg(formatSeconds(UPower.displayDevice.timeToEmpty));
            } else {
                return qsTr("Discharging");
            }
        } else if (state === UPowerDeviceState.Charging) {
            if (UPower.displayDevice?.timeToFull > 0) {
                return qsTr("%1 until full").arg(formatSeconds(UPower.displayDevice.timeToFull));
            } else {
                return qsTr("Charging");
            }
        }
        return qsTr("Unknown");
    }

    function formatSeconds(s: int): string {
        const hr = Math.floor(s / 3600);
        const min = Math.floor(s / 60) % 60;

        let comps = [];
        if (hr > 0) {
            comps.push(`${hr} hours`);
        }
        if (min > 0) {
            comps.push(`${min} mins`);
        }

        return comps.join(", ") || "Unknown time";
    }
}
