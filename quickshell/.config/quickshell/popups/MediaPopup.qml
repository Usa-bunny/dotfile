import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../components"

PanelWindow {
    id: popup
    property bool open: false

    visible: open
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    color: "transparent"

    property bool hasPlayer: false
    property bool isPlaying: false
    property string title: "Tidak ada media"
    property string artist: "-"
    property string playerName: "Player"
    property string artUrl: ""
    property int posSec: 0
    property int lenSec: 0
    property bool seeking: false

    function fmtTime(s) {
        if (s <= 0) return "0:00"
        let m = Math.floor(s / 60)
        let r = Math.floor(s % 60)
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    Process {
        id: stateProc
        command: ["bash", "-c",
            "st=$(playerctl status 2>/dev/null | head -n1); " +
            "if [ -z \"$st\" ]; then echo 'NONE'; exit 0; fi; " +
            "meta=$(playerctl metadata --format '{{playerName}}|{{title}}|{{artist}}|{{mpris:length}}|{{mpris:artUrl}}' 2>/dev/null | head -n1); " +
            "pos=$(playerctl position 2>/dev/null | head -n1 | cut -d. -f1); " +
            "echo \"$st|$meta|${pos:-0}\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = text.trim()
                if (raw === "" || raw === "NONE") {
                    popup.hasPlayer = false
                    popup.isPlaying = false
                    popup.title = "Tidak ada media"
                    popup.artist = "-"
                    popup.artUrl = ""
                    popup.posSec = 0
                    popup.lenSec = 0
                    return
                }
                let p = raw.split("|")
                popup.hasPlayer = true
                popup.isPlaying = (p[0].trim() === "Playing")
                popup.playerName = (p[1] || "Player").trim()
                popup.title = (p[2] || "Unknown Title").trim()
                popup.artist = (p[3] || "Unknown Artist").trim()
                let lenUs = parseInt(p[4]) || 0
                popup.lenSec = Math.floor(lenUs / 1000000)
                popup.artUrl = (p[5] || "").trim()
                if (!popup.seeking) {
                    popup.posSec = parseInt(p[6]) || 0
                }
            }
        }
    }

    Timer {
        interval: 800
        running: popup.open
        repeat: true
        triggeredOnStart: true
        onTriggered: stateProc.running = true
    }

    onOpenChanged: {
        if (open) stateProc.running = true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popup.open = false
    }

    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            topMargin: Theme.barHeight + 6
            leftMargin: 16
        }
        width: 320
        height: contentCol.implicitHeight + 28
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        radius: 10
        opacity: popup.open ? 1 : 0
        scale: popup.open ? 1.0 : 0.94
        transformOrigin: Item.TopLeft

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 14
            }
            spacing: 12

            // Header
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰎆 " + popup.playerName.toUpperCase()
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10; bold: true }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "󰅖"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 14 }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.open = false
                    }
                }
            }

            // Cover Art + Judul & Artist
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 56
                    height: 56
                    radius: Theme.radius
                    color: Theme.surface
                    clip: true

                    Image {
                        id: coverImg
                        anchors.fill: parent
                        source: popup.artUrl
                        fillMode: Image.PreserveAspectCrop
                        visible: popup.artUrl !== "" && status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "󰎆"
                        color: Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 24 }
                        visible: !coverImg.visible
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: popup.title
                        color: Theme.text
                        font { family: Theme.fontFamily; pixelSize: 13; bold: true }
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: popup.artist
                        color: Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 11 }
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Interactive Seek Slider + Durasi
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Slider {
                    id: seekSlider
                    Layout.fillWidth: true
                    from: 0
                    to: Math.max(1, popup.lenSec)
                    value: popup.posSec
                    enabled: popup.lenSec > 0

                    onPressedChanged: {
                        popup.seeking = pressed
                        if (!pressed) {
                            let target = Math.round(value)
                            popup.posSec = target
                            Quickshell.execDetached(["playerctl", "position", target.toString()])
                        }
                    }

                    background: Rectangle {
                        x: seekSlider.leftPadding
                        y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                        implicitHeight: 5
                        width: seekSlider.availableWidth
                        height: implicitHeight
                        radius: 2.5
                        color: Theme.surface

                        Rectangle {
                            width: seekSlider.visualPosition * parent.width
                            height: parent.height
                            color: Theme.accent
                            radius: 2.5
                        }
                    }

                    handle: Rectangle {
                        x: seekSlider.leftPadding + seekSlider.visualPosition * (seekSlider.availableWidth - width)
                        y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                        implicitWidth: 12
                        implicitHeight: 12
                        radius: 6
                        color: Theme.accent
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: popup.fmtTime(seekSlider.pressed ? seekSlider.value : popup.posSec)
                        color: Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 10 }
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: popup.fmtTime(popup.lenSec)
                        color: Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 10 }
                    }
                }
            }

            // Tombol Kontrol: Prev / Play-Pause / Next
            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 36; height: 36; radius: 18
                    color: Theme.surface
                    Text {
                        anchors.centerIn: parent
                        text: "󰒮"
                        color: Theme.text
                        font { family: Theme.fontFamily; pixelSize: 16 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["playerctl", "previous"])
                            stateProc.running = true
                        }
                    }
                }

                Rectangle {
                    width: 44; height: 44; radius: 22
                    color: Theme.accent
                    Text {
                        anchors.centerIn: parent
                        text: popup.isPlaying ? "󰏤" : "󰐊"
                        color: Theme.accentText
                        font { family: Theme.fontFamily; pixelSize: 20 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            popup.isPlaying = !popup.isPlaying
                            Quickshell.execDetached(["playerctl", "play-pause"])
                        }
                    }
                }

                Rectangle {
                    width: 36; height: 36; radius: 18
                    color: Theme.surface
                    Text {
                        anchors.centerIn: parent
                        text: "󰒭"
                        color: Theme.text
                        font { family: Theme.fontFamily; pixelSize: 16 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["playerctl", "next"])
                            stateProc.running = true
                        }
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}