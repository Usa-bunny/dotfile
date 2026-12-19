import Quickshell
import QtQuick
import QtQuick.Layouts
import "components"
import "bar"
import "popups"

ShellRoot {
    ControlCenter {
        id: controlCenter
    }

    CalendarWeather {
        id: calendarWeather
    }

    PanelWindow {
        id: bar
        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: Theme.barHeight
        color: Theme.bg

        Rectangle {
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
            }
            height: 1
            color: Theme.border
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 16
                rightMargin: 16
            }
            spacing: 12

            Workspaces {}

            Item { Layout.fillWidth: true }

            Clock {
                onToggleCalendar: {
                    controlCenter.open = false
                    calendarWeather.open = !calendarWeather.open
                }
            }

            Item { Layout.fillWidth: true }

            SystemTray {
                onToggleControlCenter: {
                    calendarWeather.open = false
                    controlCenter.open = !controlCenter.open
                }
            }
        }
    }
}