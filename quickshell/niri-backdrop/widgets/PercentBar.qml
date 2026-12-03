// PercentBar.qml
import QtQuick

import qs.config

Item {
    id: percentBar

    property real value: 0
    property real maximum: 1

    property color bgColor: Colours.polar2
    property color fgColor: Colours.power1
    property color overfillColor: Colours.power0

    // TODO: better solution
    property Gradient overfillGradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 1 - ((percentBar.value - percentBar.maximum) / percentBar.maximum); color: percentBar.fgColor }
        GradientStop { position: 1; color: percentBar.overfillColor }
    }

    property bool active: true
    property bool overfilled: value > maximum

    Rectangle {
        id: bg
        anchors.fill: parent
        color: percentBar.bgColor
        radius: height / 2

        Rectangle {
            id: fg
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            implicitWidth: Math.min(parent.width, parent.width * (percentBar.value / percentBar.maximum))

            color: percentBar.fgColor
            gradient: percentBar.overfilled ? percentBar.overfillGradient : null

            radius: parent.radius
            opacity: percentBar.active ? 1.0 : 0.5

            Behavior on opacity {
                NumberAnimation {
                    duration: 250
                    easing.type: Easing.Linear
                }
            }
        }
    }
}
