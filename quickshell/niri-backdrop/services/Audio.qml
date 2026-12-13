// Audio.qml
pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

import qs.services.devices

Singleton {
    id: root

    readonly property bool ready: Pipewire.ready
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    readonly property var sinks: [...Pipewire.nodes.values].filter(n => n.isSink)

    function setDefaultSink(sink: PwNode) {
        console.log("[Audio] Switched sink to:", sink.name);
        if (sink) { Pipewire.preferredDefaultAudioSink = sink; }
    }

    readonly property real volume: Pipewire.defaultAudioSink?.audio?.volume ?? 0.0
    function setVolume(volume) { if (Pipewire.defaultAudioSink) { Pipewire.defaultAudioSink.audio.volume = volume; } }

    readonly property bool muted: Pipewire.defaultAudioSink?.audio?.muted ?? false
    function toggleMute() { if (Pipewire.defaultAudioSink) { Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted; } }
    function setMuted(muted) { if (Pipewire.defaultAudioSink) { Pipewire.defaultAudioSink.audio.muted = muted; } }

    readonly property string name: Pipewire.defaultAudioSink?.name ?? "Unknown"
    readonly property string description: Pipewire.defaultAudioSink?.description ?? Pipewire.defaultAudioSink?.name ?? "Unknown"
    readonly property bool bluetooth: props?.["api.bluez5.address"] !== undefined;

    readonly property var device: Devices.getDevice({
        identifier: root.name,
        name: root.description,
        mac: props?.["api.bluez5.address"] ?? undefined,
    })

    readonly property var props: {
        let props = {};
        if (ready && Pipewire.defaultAudioSink != null) {
            for (const [key, value] of Object.entries(Pipewire.defaultAudioSink?.properties)) {
                // console.log(`${key}: ${value}`);
                props[key] = value;
            }
        }
        return props;
    }
}
