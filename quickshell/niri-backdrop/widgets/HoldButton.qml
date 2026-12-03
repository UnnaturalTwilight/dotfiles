// HoldButton.qml
import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Shapes

import qs.config

DelayButton {
    id: control
    required property string symbol
    property int buttonSize: 60

    property color bgColor: "transparent"
    property color bgColorHover: Colours.highlight
    property color borderColor: Colours.polar2
    property color fgColor: Colours.gray
    property color activeColor: Colours.power1

    text: control.symbol
    delay: 1000
    implicitHeight: buttonSize
    implicitWidth: buttonSize

    icon {
        source: Quickshell.env("XDG_CONFIG_HOME") + "/assets/Icons/" + control.symbol + ".svg"
        height: control.buttonSize * 0.7
        width: control.buttonSize * 0.7
    }

    display: AbstractButton.IconOnly

    contentItem: IconLabel {
        spacing: control.spacing
        mirrored: control.mirrored
        display: control.display

        icon: control.icon
        defaultIconColor: control.hovered ? control.activeColor : control.fgColor
        opacity: control.enabled ? 1 : 0.6

        Behavior on opacity {
            NumberAnimation {
                duration: 100
            }
        }
    }

    background: Rectangle {
        anchors.fill: parent
        radius: control.buttonSize / 4
        color: control.bgColor
        border.color: control.borderColor
        border.width: 2

        Shape {
            anchors.centerIn: parent
            implicitWidth: parent.width
            height: parent.height
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                // p = 2 * [ a + b - r * ( 4 - π ) ]
                property real perimeter: 2 * (2 * control.buttonSize - (control.buttonSize / 4) * (4 - Math.PI))
                strokeWidth: 4
                strokeColor: control.activeColor
                strokeStyle: ShapePath.DashLine
                dashPattern: [control.progress * (perimeter / strokeWidth), (perimeter / strokeWidth) - (control.progress * (perimeter / strokeWidth))]
                dashOffset: -(control.buttonSize / 4) / strokeWidth
                startX: 0
                startY: 0
                PathRectangle {
                    width: control.buttonSize
                    height: control.buttonSize
                    radius: control.buttonSize / 4
                    bevel: false
                }
                capStyle: ShapePath.RoundCap
                fillColor: control.hovered ? control.bgColorHover : "transparent"
            }
        }
    }
}
