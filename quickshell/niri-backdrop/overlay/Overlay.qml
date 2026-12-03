// Overlay.qml
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick

import qs.services
import qs.services.notifications

// qmllint disable
PanelWindow {
// qmllint enable
    id: overlayPanel
    screen: modelData
    property var modelData
    property bool panelVisible: System.panelVisible && (overlayPanel.modelData === System.primaryScreen)
    property bool drawingTablet: overlayPanel.modelData.model === "Kamvas 12"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "overlay-qs-" + modelData.name
    color: "transparent"
    surfaceFormat.opaque: false

    anchors {
        top: true
        right: true
        left: true
        bottom: true
    }

    mask: maskRegion

    Region {
        id: maskRegion
        item: overlayPanel.panelVisible ? null : notificationStack.contentItem
        radius: 20
        regions: [
            overviewButtonsLoader.item?.shown ? overviewButtonsLoader.item?.maskZone : null,
            overlayPanel.panelVisible ? panels.maskZone : null
        ]
    }

    BackgroundEffect.blurRegion: panelVisible ? panels.blurZone : notifBlurZone

    Region {
        id: notifBlurZone
        regions: notifBlurRegions.instances
    }

    Variants {
        id: notifBlurRegions
        model: {
            notificationStack.contentItem.visibleChildren.filter(child => child instanceof Rectangle);
        }

        delegate: Region {
            required property Item modelData
            item: modelData
            radius: 20
        }
    }

    Panels {
        id: panels
        // screen: modelData
        visible: overlayPanel.panelVisible
        onNeedsKeyboardFocus: (focused) => {
            overlayPanel.WlrLayershell.keyboardFocus = focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        }
    }

    ListView {
        id: notificationStack
        visible: !overlayPanel.panelVisible

        x: overlayPanel.modelData?.width - (40 + implicitWidth)
        y: 40
        implicitWidth: 400
        implicitHeight: overlayPanel.modelData?.height - 40
        spacing: 10

        interactive: false

        model: ScriptModel {
            values: NotifServer.list.filter(notif => notif?.onscreen)
        }
        delegate: Notification {
            onNeedsKeyboardFocus: (focused) => {
                overlayPanel.WlrLayershell.keyboardFocus = focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            }
        }

        add: Transition {
            NumberAnimation {
                properties: "x"
                from: 500
                duration: 250
                easing.type: Easing.OutQuad
            }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: 250
                    easing.type: Easing.InQuad
                }
                NumberAnimation {
                    properties: "x"
                    to: 500
                    duration: 250
                    easing.type: Easing.InQuad
                }
            }
        }

        displaced: Transition {
            NumberAnimation {
                properties: "x,y"
                duration: 250
                easing.type: Easing.InOutQuad
            }
        }
    }

    Loader {
        id: osdLoader
        x: (overlayPanel.modelData?.width - 400) / 2
        y: overlayPanel.modelData?.height - 100

        sourceComponent: OSD {
            id: brightnessOsd
            value: Brightness.screenValue
            icon: "󰃟 "

            Connections {
                target: Brightness
                function onShowBrightnessOsd(): void {
                    brightnessOsd.showOsd();
                }
            }
        }
        active: (overlayPanel.modelData === System.primaryScreen)
    }

    Loader {
        id: overviewButtonsLoader
        x: 20
        y: 20

        sourceComponent: OverviewButtons {
            id: overviewButtons
            drawingTablet: overlayPanel.drawingTablet
        }

        active: overlayPanel.drawingTablet
        asynchronous: true
        visible: overlayPanel.drawingTablet && (status == Loader.Ready)
    }
}
