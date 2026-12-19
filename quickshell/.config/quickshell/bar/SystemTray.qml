import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../components"

Item {
    id: tray
    signal toggleControlCenter()

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight

    property string batteryPct: "--"
    property bool batteryCharging: false
    property string volumePct: "--"
    property bool volumeMuted: false
    property string wifiStatus: "Off"
    property bool wifiOn: false

    Process {
        id: batProc
        command: ["bash", "-c", "cap=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1); st=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -n1); echo \"${cap:-AC}|${st:-Full}\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let parts = text.trim().split("|")
                tray.batteryPct = parts[0] || "AC"
                tray.batteryCharging = (parts[1] === "Charging")
            }
        }
    }

    Process {
        id: volProc
        command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || echo 'Volume: 0.00'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = text.trim()
                tray.volumeMuted = raw.includes("MUTED")
                let m = raw.match(/([0-9.]+)/)
                tray.volumePct = m ? Math.round(parseFloat(m[1]) * 100).toString() : "0"
            }
        }
    }

    Process {
        id: wifiProc
        command: ["bash", "-c", "nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let ssid = text.trim()
                if (ssid !== "") {
                    tray.wifiOn = true
                    tray.wifiStatus = ssid
                } else {
                    tray.wifiOn = false
                    tray.wifiStatus = "Disconnected"
                }
            }
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            batProc.running = true
            volProc.running = true
            wifiProc.running = true
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 12

        Text {
            text: (tray.wifiOn ? "󰤨 " : "󰤭 ") + tray.wifiStatus
            color: tray.wifiOn ? Theme.text : Theme.textMuted
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize }
        }

        Text {
            text: tray.volumeMuted
                ? "󰝟 Mute"
                : (parseInt(tray.volumePct) < 50 ? "󰖀 " : "󰕾 ") + tray.volumePct + "%"
            color: tray.volumeMuted ? Theme.textMuted : Theme.text
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize }
        }

        Text {
            text: (tray.batteryCharging ? "󰂄 " : "󰁹 ") + tray.batteryPct + (tray.batteryPct === "AC" ? "" : "%")
            color: tray.batteryCharging ? "#4ade80" : Theme.text
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tray.toggleControlCenter()
    }
}