import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "."

RowLayout {
    id: root
    property string icon: ""
    property int value: 50
    signal moved(int newValue)

    spacing: 10
    Layout.fillWidth: true

    Text {
        text: root.icon
        color: Theme.text
        font {
            family: Theme.fontFamily
            pixelSize: 15
        }
        Layout.preferredWidth: 22
        horizontalAlignment: Text.AlignHCenter
    }

    Slider {
        id: slider
        Layout.fillWidth: true
        from: 0
        to: 100
        stepSize: 1
        value: root.value

        onMoved: root.moved(Math.round(value))

        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            implicitWidth: 160
            implicitHeight: 6
            width: slider.availableWidth
            height: implicitHeight
            radius: 3
            color: Theme.surface

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                color: Theme.accent
                radius: 3
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            implicitWidth: 14
            implicitHeight: 14
            radius: 7
            color: slider.pressed ? Theme.textMuted : Theme.accent
            border.color: Theme.bg
            border.width: 2
        }
    }

    Text {
        text: Math.round(slider.value) + "%"
        color: Theme.textMuted
        font {
            family: Theme.fontFamily
            pixelSize: 11
        }
        Layout.preferredWidth: 36
        horizontalAlignment: Text.AlignRight
    }
}