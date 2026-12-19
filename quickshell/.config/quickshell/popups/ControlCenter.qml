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

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    color: "transparent"

    // State
    property bool wifiOn: false
    property string wifiSsid: "Disconnected"
    property bool wifiExpanded: false
    property var wifiList: []

    property bool btOn: false
    property string btDevice: "Not connected"
    property bool btExpanded: false
    property var btList: []

    property int volPct: 50
    property bool volMuted: false
    property int briPct: 50

    property bool keepAwake: false

    // Cek status awal & saat dibuka
    function refreshAll() {
        wifiStateProc.running = true
        btStateProc.running = true
        volStateProc.running = true
        briStateProc.running = true
        awakeStateProc.running = true
    }

    Process {
        id: awakeStateProc
        command: ["bash", "-c", "pgrep -x hypridle > /dev/null && echo off || echo on"]
        stdout: StdioCollector {
            onStreamFinished: popup.keepAwake = (text.trim() === "on")
        }
    }

    Component.onCompleted: refreshAll()
    onOpenChanged: {
        if (open) {
            refreshAll()
        } else {
            wifiExpanded = false
            btExpanded = false
        }
    }

    Process {
        id: wifiStateProc
        command: ["bash", "-c", "echo \"$(nmcli radio wifi)|$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1==\"yes\"{print $2; exit}')\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let parts = text.trim().split("|")
                popup.wifiOn = parts[0] === "enabled"
                popup.wifiSsid = (parts.length > 1 && parts[1] !== "") ? parts[1] : (popup.wifiOn ? "Disconnected" : "Off")
            }
        }
    }

    Process {
        id: wifiScanProc
        command: ["bash", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL dev wifi list 2>/dev/null | awk -F: '$2!=\"\"{print $1\"|\"$2\"|\"$3}' | head -n 8"]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n").filter(l => l.trim() !== "")
                let res = []
                for (let l of lines) {
                    let p = l.split("|")
                    if (p.length >= 3) {
                        res.push({ active: p[0].trim() === "*", ssid: p[1], signal: p[2] })
                    }
                }
                popup.wifiList = res
            }
        }
    }

    Process {
        id: btStateProc
        command: ["bash", "-c", "power=$(bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off); dev=$(bluetoothctl devices Connected 2>/dev/null | head -n1 | cut -d' ' -f3-); echo \"$power|$dev\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let parts = text.trim().split("|")
                popup.btOn = parts[0] === "on"
                popup.btDevice = (parts.length > 1 && parts[1] !== "") ? parts[1] : (popup.btOn ? "Not connected" : "Off")
            }
        }
    }

    Process {
        id: btScanProc
        command: ["bash", "-c", "bluetoothctl devices 2>/dev/null | head -n 8"]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n").filter(l => l.startsWith("Device "))
                let res = []
                for (let l of lines) {
                    let parts = l.split(" ")
                    let mac = parts[1]
                    let name = parts.slice(2).join(" ")
                    res.push({ mac: mac, name: name })
                }
                popup.btList = res
            }
        }
    }

    Process {
        id: volStateProc
        command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || echo 'Volume: 0.00'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = text.trim()
                popup.volMuted = raw.includes("MUTED")
                let m = raw.match(/([0-9.]+)/)
                popup.volPct = m ? Math.round(parseFloat(m[1]) * 100) : 0
            }
        }
    }

    Process {
        id: briStateProc
        command: ["bash", "-c", "brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%' || echo 100"]
        stdout: StdioCollector {
            onStreamFinished: popup.briPct = parseInt(text.trim()) || 0
        }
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
        width: 310
        height: contentCol.implicitHeight + 28
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        radius: 10
        clip: true

        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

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
                    text: "Control Center"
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

            // Tombol Wi-Fi & Bluetooth
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    height: 54
                    radius: Theme.radius
                    color: popup.wifiOn ? Theme.accent : Theme.surface

                    ColumnLayout {
                        anchors { fill: parent; margins: 8 }
                        spacing: 2
                        RowLayout {
                            spacing: 6
                            Text {
                                text: popup.wifiOn ? "󰤨" : "󰤭"
                                color: popup.wifiOn ? Theme.accentText : Theme.textMuted
                                font { family: Theme.fontFamily; pixelSize: 14 }
                            }
                            Text {
                                text: "Wi-Fi"
                                color: popup.wifiOn ? Theme.accentText : Theme.text
                                font { family: Theme.fontFamily; pixelSize: 12; bold: true }
                            }
                        }
                        Text {
                            text: popup.wifiSsid
                            color: popup.wifiOn ? Theme.accentText : Theme.textMuted
                            font { family: Theme.fontFamily; pixelSize: 10 }
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            popup.btExpanded = false
                            popup.wifiExpanded = !popup.wifiExpanded
                            if (popup.wifiExpanded) wifiScanProc.running = true
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 54
                    radius: Theme.radius
                    color: popup.btOn ? Theme.accent : Theme.surface

                    ColumnLayout {
                        anchors { fill: parent; margins: 8 }
                        spacing: 2
                        RowLayout {
                            spacing: 6
                            Text {
                                text: popup.btOn ? "󰂯" : "󰂲"
                                color: popup.btOn ? Theme.accentText : Theme.textMuted
                                font { family: Theme.fontFamily; pixelSize: 14 }
                            }
                            Text {
                                text: "Bluetooth"
                                color: popup.btOn ? Theme.accentText : Theme.text
                                font { family: Theme.fontFamily; pixelSize: 12; bold: true }
                            }
                        }
                        Text {
                            text: popup.btDevice
                            color: popup.btOn ? Theme.accentText : Theme.textMuted
                            font { family: Theme.fontFamily; pixelSize: 10 }
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            popup.wifiExpanded = false
                            popup.btExpanded = !popup.btExpanded
                            if (popup.btExpanded) btScanProc.running = true
                        }
                    }
                }
            }

            // Accordion List Wi-Fi
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: popup.wifiExpanded ? (wifiCol.implicitHeight + 12) : 0
                visible: Layout.preferredHeight > 0
                clip: true
                color: Theme.surface
                radius: Theme.radius

                Behavior on Layout.preferredHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                ColumnLayout {
                    id: wifiCol
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 6 }
                    spacing: 4

                    Repeater {
                        model: popup.wifiList
                        Rectangle {
                            Layout.fillWidth: true
                            height: 28
                            radius: 4
                            color: modelData.active ? "#3a3a3a" : "transparent"

                            RowLayout {
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                Text {
                                    text: (modelData.active ? "󰄬 " : "󰤨 ") + modelData.ssid
                                    color: Theme.text
                                    font { family: Theme.fontFamily; pixelSize: 11 }
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: modelData.signal + "%"
                                    color: Theme.textMuted
                                    font { family: Theme.fontFamily; pixelSize: 10 }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", modelData.ssid])
                                    popup.wifiSsid = "Connecting..."
                                    popup.wifiExpanded = false
                                }
                            }
                        }
                    }
                }
            }

            // Accordion List Bluetooth
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: popup.btExpanded ? (btCol.implicitHeight + 12) : 0
                visible: Layout.preferredHeight > 0
                clip: true
                color: Theme.surface
                radius: Theme.radius

                Behavior on Layout.preferredHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                ColumnLayout {
                    id: btCol
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 6 }
                    spacing: 4

                    Repeater {
                        model: popup.btList
                        Rectangle {
                            Layout.fillWidth: true
                            height: 28
                            radius: 4
                            color: "transparent"

                            Text {
                                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 8; right: parent.right }
                                text: "󰂯 " + modelData.name
                                color: Theme.text
                                font { family: Theme.fontFamily; pixelSize: 11 }
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["bluetoothctl", "connect", modelData.mac])
                                    popup.btDevice = "Connecting..."
                                    popup.btExpanded = false
                                }
                            }
                        }
                    }
                }
            }

            // Tombol Keep Awake (Matikan hypridle sementara)
            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: Theme.radius
                color: popup.keepAwake ? Theme.accent : Theme.surface

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: popup.keepAwake ? "󰅶" : "󰛊"
                        color: popup.keepAwake ? Theme.accentText : Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 15 }
                    }
                    Text {
                        text: popup.keepAwake ? "Keep Awake: ON" : "Keep Awake: OFF"
                        color: popup.keepAwake ? Theme.accentText : Theme.text
                        font { family: Theme.fontFamily; pixelSize: 11; bold: popup.keepAwake }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        popup.keepAwake = !popup.keepAwake
                        if (popup.keepAwake) {
                            Quickshell.execDetached(["pkill", "hypridle"])
                        } else {
                            Quickshell.execDetached(["bash", "-c", "hypridle > /dev/null 2>&1 & disown"])
                        }
                    }
                }
            }
            

            // Slider Audio & Brightness
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    SliderRow {
                        icon: popup.volMuted ? "󰝟" : "󰕾"
                        value: popup.volPct
                        onMoved: v => {
                            popup.volPct = v
                            popup.volMuted = false
                            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "0"])
                            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", v + "%"])
                        }
                    }
                }

                SliderRow {
                    icon: "󰃠"
                    value: popup.briPct
                    onMoved: v => {
                        popup.briPct = v
                        Quickshell.execDetached(["brightnessctl", "set", v + "%"])
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }

            // Power Menu Mini
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: [
                        { icon: "󰌾", cmd: ["hyprlock"] },
                        { icon: "󰤄", cmd: ["systemctl", "suspend"] },
                        { icon: "󰜉", cmd: ["systemctl", "reboot"] },
                        { icon: "󰐥", cmd: ["systemctl", "poweroff"] }
                    ]
                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: Theme.radius
                        color: Theme.surface
                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon
                            color: Theme.text
                            font { family: Theme.fontFamily; pixelSize: 14 }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                popup.open = false
                                Quickshell.execDetached(modelData.cmd)
                            }
                        }
                    }
                }
            }
        }
    }
}