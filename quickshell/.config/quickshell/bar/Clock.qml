import QtQuick
import "../components"

Item {
    id: clockRoot
    signal toggleCalendar()

    implicitWidth: clockText.implicitWidth + 16
    implicitHeight: Theme.barHeight

    property string currentTime: ""

    Text {
        id: clockText
        anchors.centerIn: parent
        text: clockRoot.currentTime
        color: Theme.text
        font {
            family: Theme.fontFamily
            pixelSize: Theme.fontSize
            bold: true
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            clockRoot.currentTime = Qt.formatDateTime(new Date(), "ddd, dd MMM  •  HH:mm")
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: clockRoot.toggleCalendar()
    }
}