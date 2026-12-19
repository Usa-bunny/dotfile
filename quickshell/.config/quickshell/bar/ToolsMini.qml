import QtQuick
import QtQuick.Layouts
import "../components"

RowLayout {
    id: toolsRoot
    signal openClipboard()
    signal openNotes()
    signal openDiag()
    signal openWallpaper()

    spacing: 10

    Text {
        text: "󰸉"
        color: Theme.textMuted
        font { family: Theme.fontFamily; pixelSize: 14 }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toolsRoot.openWallpaper()
        }
    }

    Text {
        text: "󰍛"
        color: Theme.textMuted
        font { family: Theme.fontFamily; pixelSize: 14 }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toolsRoot.openDiag()
        }
    }

    Text {
        text: "󰅌"
        color: Theme.textMuted
        font { family: Theme.fontFamily; pixelSize: 14 }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toolsRoot.openClipboard()
        }
    }

    Text {
        text: "󰎞"
        color: Theme.textMuted
        font { family: Theme.fontFamily; pixelSize: 14 }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toolsRoot.openNotes()
        }
    }
}