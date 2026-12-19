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

    property int cpuPct: 0
    property int ramPct: 0
    property string ramText: "-- / -- GiB"
    property int diskPct: 0
    property string diskText: "-- / --"
    property string tempText: "--°C"
    property string uptimeText: "--"

    Process {
        id: diagProc
        command: ["bash", "-c",
            "cpu=$(top -bn1 | awk '/Cpu\\(s\\)/{print int(100-$8)}' 2>/dev/null || echo 0); " +
            "read -r mem_tot mem_used <<< $(free -m | awk '/Mem:/{print $2, $3}'); " +
            "mem_pct=$(( mem_tot > 0 ? mem_used * 100 / mem_tot : 0 )); " +
            "mem_txt=$(awk -v u=\"$mem_used\" -v t=\"$mem_tot\" 'BEGIN{printf \"%.1f / %.1f GiB\", u/1024, t/1024}'); " +
            "read -r d_pct d_used d_tot <<< $(df -h / | awk 'NR==2{gsub(/%/,\"\",$5); print $5, $3, $2}'); " +
            "temp=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -nr | head -n1 | awk '{printf \"%d°C\", $1/1000}'); " +
            "[ -z \"$temp\" ] && temp='N/A'; " +
            "up=$(uptime -p 2>/dev/null | sed 's/^up //' || echo '--'); " +
            "printf '%s|%s|%s|%s|%s / %s|%s|%s\\n' \"$cpu\" \"$mem_pct\" \"$mem_txt\" \"$d_pct\" \"$d_used\" \"$d_tot\" \"$temp\" \"$up\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                let p = text.trim().split("|")
                if (p.length >= 7) {
                    popup.cpuPct = parseInt(p[0]) || 0
                    popup.ramPct = parseInt(p[1]) || 0
                    popup.ramText = p[2]
                    popup.diskPct = parseInt(p[3]) || 0
                    popup.diskText = p[4]
                    popup.tempText = p[5]
                    popup.uptimeText = p[6]
                }
            }
        }
    }

    Timer {
        interval: 2000
        running: popup.open
        repeat: true
        triggeredOnStart: true
        onTriggered: diagProc.running = true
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
        width: 300
        height: contentCol.implicitHeight + 28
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
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 14
            }
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰍛 System Diagnosis"
                    color: Theme.text
                    font { family: Theme.fontFamily; pixelSize: 13; bold: true }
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

            // CPU
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "CPU"; color: Theme.textMuted; font { family: Theme.fontFamily; pixelSize: 11 } }
                    Item { Layout.fillWidth: true }
                    Text { text: popup.cpuPct + "%"; color: Theme.text; font { family: Theme.fontFamily; pixelSize: 11; bold: true } }
                }
                Rectangle {
                    Layout.fillWidth: true; height: 6; radius: 3; color: Theme.surface
                    Rectangle {
                        width: parent.width * Math.min(1, popup.cpuPct / 100)
                        height: parent.height; radius: 3
                        color: popup.cpuPct > 85 ? "#f87171" : Theme.accent
                        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    }
                }
            }

            // RAM
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "RAM"; color: Theme.textMuted; font { family: Theme.fontFamily; pixelSize: 11 } }
                    Item { Layout.fillWidth: true }
                    Text { text: popup.ramText + " (" + popup.ramPct + "%)"; color: Theme.text; font { family: Theme.fontFamily; pixelSize: 11; bold: true } }
                }
                Rectangle {
                    Layout.fillWidth: true; height: 6; radius: 3; color: Theme.surface
                    Rectangle {
                        width: parent.width * Math.min(1, popup.ramPct / 100)
                        height: parent.height; radius: 3
                        color: popup.ramPct > 85 ? "#f87171" : Theme.accent
                        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    }
                }
            }

            // Disk
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Disk (/)"; color: Theme.textMuted; font { family: Theme.fontFamily; pixelSize: 11 } }
                    Item { Layout.fillWidth: true }
                    Text { text: popup.diskText + " (" + popup.diskPct + "%)"; color: Theme.text; font { family: Theme.fontFamily; pixelSize: 11; bold: true } }
                }
                Rectangle {
                    Layout.fillWidth: true; height: 6; radius: 3; color: Theme.surface
                    Rectangle {
                        width: parent.width * Math.min(1, popup.diskPct / 100)
                        height: parent.height; radius: 3
                        color: popup.diskPct > 90 ? "#f87171" : Theme.accent
                        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }

            // Suhu & Uptime
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    height: 44
                    radius: Theme.radius
                    color: Theme.surface
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 1
                        Text {
                            text: "󰔏 Suhu"
                            color: Theme.textMuted
                            Layout.alignment: Qt.AlignHCenter
                            font {
                                family: Theme.fontFamily
                                pixelSize: 10
                            }
                        }
                        Text {
                            text: popup.tempText
                            color: Theme.text
                            Layout.alignment: Qt.AlignHCenter
                            font {
                                family: Theme.fontFamily
                                pixelSize: 12
                                bold: true
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 44
                    radius: Theme.radius
                    color: Theme.surface
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 1
                        Text {
                            text: "󰅐 Uptime"
                            color: Theme.textMuted
                            Layout.alignment: Qt.AlignHCenter
                            font {
                                family: Theme.fontFamily
                                pixelSize: 10
                            }
                        }
                        Text {
                            text: popup.uptimeText
                            color: Theme.text
                            elide: Text.ElideRight
                            Layout.maximumWidth: 120
                            Layout.alignment: Qt.AlignHCenter
                            font {
                                family: Theme.fontFamily
                                pixelSize: 10
                                bold: true
                            }
                        }
                    }
                }
            }
        }
    }
}