import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../components"

RowLayout {
    spacing: 6

    Repeater {
        model: 5
        Rectangle {
            property int wsId: index + 1
            property bool isActive: Hyprland.focusedMonitor && Hyprland.focusedMonitor.activeWorkspace
                ? Hyprland.focusedMonitor.activeWorkspace.id === wsId
                : false

            width: isActive ? 28 : 20
            height: 20
            radius: Theme.radius
            color: isActive ? Theme.accent : Theme.surface

            Behavior on width { NumberAnimation { duration: 120 } }

            Text {
                anchors.centerIn: parent
                text: wsId
                color: isActive ? Theme.accentText : Theme.textMuted
                font {
                    family: Theme.fontFamily
                    pixelSize: 11
                    bold: isActive
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + wsId)
            }
        }
    }
}