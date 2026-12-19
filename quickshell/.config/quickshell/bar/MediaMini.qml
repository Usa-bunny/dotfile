import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../components"

Item {
    id: mediaRoot
    signal toggleMediaPopup()

    property bool hasPlayer: false
    property bool isPlaying: false
    property string title: ""
    property string artUrl: ""
    property string activePlayer: ""

    visible: hasPlayer
    implicitWidth: hasPlayer ? pill.implicitWidth : 0
    implicitHeight: Theme.barHeight

    Process {
        id: mediaProc
        command: ["bash", "-c",
            "p=$(playerctl -l 2>/dev/null | head -n1); " +
            "if [ -z \"$p\" ]; then echo 'NONE'; exit 0; fi; " +
            "st=$(playerctl -p \"$p\" status 2>/dev/null | head -n1); " +
            "meta=$(playerctl -p \"$p\" metadata --format '{{title}}|{{mpris:artUrl}}' 2>/dev/null | head -n1); " +
            "echo \"$p|$st|$meta\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = text.trim()
                if (raw === "" || raw === "NONE") {
                    mediaRoot.hasPlayer = false
                    mediaRoot.isPlaying = false
                    return
                }
                let parts = raw.split("|")
                mediaRoot.hasPlayer = true
                mediaRoot.activePlayer = (parts[0] || "").trim()
                mediaRoot.isPlaying = (parts[1] || "").trim() === "Playing"
                mediaRoot.title = (parts[2] || "Unknown").trim()
                mediaRoot.artUrl = (parts[3] || "").trim()
            }
        }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: mediaProc.running = true
    }

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: Math.min(row.implicitWidth + 14, 210)
        height: 24
        radius: Theme.radius
        color: Theme.surface

        RowLayout {
            id: row
            anchors {
                fill: parent
                leftMargin: 4
                rightMargin: 8
            }
            spacing: 6

            // Thumbnail Mini
            Rectangle {
                width: 16
                height: 16
                radius: 4
                color: "#333333"
                clip: true

                Image {
                    id: miniArt
                    anchors.fill: parent
                    source: mediaRoot.artUrl
                    fillMode: Image.PreserveAspectCrop
                    visible: mediaRoot.artUrl !== "" && status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    text: mediaRoot.isPlaying ? "󰏤" : "󰐊"
                    color: mediaRoot.isPlaying ? Theme.accent : Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10 }
                    visible: !miniArt.visible
                }
            }

            Text {
                Layout.fillWidth: true
                text: mediaRoot.title
                color: Theme.text
                font { family: Theme.fontFamily; pixelSize: 11 }
                elide: Text.ElideRight
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: mouse => {
                let target = mediaRoot.activePlayer ? ["-p", mediaRoot.activePlayer] : []
                if (mouse.button === Qt.LeftButton) {
                    mediaRoot.toggleMediaPopup()
                } else if (mouse.button === Qt.MiddleButton) {
                    mediaRoot.isPlaying = !mediaRoot.isPlaying
                    Quickshell.execDetached(["playerctl"].concat(target, ["play-pause"]))
                } else if (mouse.button === Qt.RightButton) {
                    Quickshell.execDetached(["playerctl"].concat(target, ["next"]))
                }
            }
        }
    }
}