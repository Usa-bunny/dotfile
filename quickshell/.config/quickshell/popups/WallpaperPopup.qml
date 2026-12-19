import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: popup
    property bool open: false

    visible: open
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"

    property var wallpapers: []
    property string currentDir: Quickshell.env("HOME") + "/Pictures"

    Process {
        id: listWallProc
        command: ["bash", "-c",
            "dir=\"$HOME/Pictures/Wallpapers\"; " +
            "[ ! -d \"$dir\" ] && dir=\"$HOME/Pictures\"; " +
            "find \"$dir\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) 2>/dev/null | sort | head -n 30"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n").filter(l => l.trim() !== "")
                popup.wallpapers = lines
            }
        }
    }

    onOpenChanged: {
        if (open) listWallProc.running = true
    }

    function applyWallpaper(path) {
        // Preload lalu set ke semua monitor lewat hyprctl hyprpaper
        Quickshell.execDetached(["bash", "-c",
            "hyprctl hyprpaper unload all; " +
            "hyprctl hyprpaper preload '" + path + "'; " +
            "hyprctl hyprpaper wallpaper '," + path + "'"
        ])
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popup.open = false
    }

    Rectangle {
        anchors {
            top: parent.top
            right: parent.right
            topMargin: Theme.barHeight + 6
            rightMargin: 12
        }
        width: 390
        height: 410
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        radius: 10
        opacity: popup.open ? 1 : 0
        scale: popup.open ? 1.0 : 0.94
        transformOrigin: Item.TopRight

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors { fill: parent; margins: 14 }
            spacing: 10

            // Header
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰸉 Wallpaper Picker"
                    color: Theme.text
                    font { family: Theme.fontFamily; pixelSize: 13; bold: true }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "󰑐"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 14 }
                    Layout.rightMargin: 6
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: listWallProc.running = true
                    }
                }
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

            // Grid Thumbnail Wallpaper
            GridView {
                id: wallGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: 118
                cellHeight: 78
                model: popup.wallpapers

                delegate: Item {
                    width: wallGrid.cellWidth
                    height: wallGrid.cellHeight

                    Rectangle {
                        anchors {
                            fill: parent
                            margins: 4
                        }
                        radius: Theme.radius
                        color: Theme.surface
                        border.color: wallMouse.containsMouse ? Theme.accent : Theme.border
                        border.width: wallMouse.containsMouse ? 2 : 1
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: "file://" + modelData
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 220
                            sourceSize.height: 140
                        }

                        MouseArea {
                            id: wallMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: popup.applyWallpaper(modelData)
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "Tidak ada gambar di ~/Pictures"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 11 }
                    visible: popup.wallpapers.length === 0
                }
            }

            // Footer
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: popup.wallpapers.length + " gambar ditemukan"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10 }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "~/Pictures/Wallpapers"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10 }
                }
            }
        }
    }
}