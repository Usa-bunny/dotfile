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

    // === State Kalender ===
    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    readonly property int todayDate: new Date().getDate()
    readonly property int todayMonth: new Date().getMonth()
    readonly property int todayYear: new Date().getFullYear()
    readonly property var monthNames: ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
    readonly property var dayNames: ["Min", "Sen", "Sel", "Rab", "Kam", "Jum", "Sab"]

    property int daysInMonth: new Date(viewYear, viewMonth + 1, 0).getDate()
    property int firstDayOffset: new Date(viewYear, viewMonth, 1).getDay()

    function changeMonth(delta) {
        let m = viewMonth + delta
        let y = viewYear
        if (m < 0) { m = 11; y -= 1 }
        if (m > 11) { m = 0; y += 1 }
        viewMonth = m
        viewYear = y
    }

    // === State Cuaca (Open-Meteo Malang, tanpa API key) ===
    property string weatherCity: "Malang"
    property string weatherIcon: "󰖐"
    property string weatherTemp: "--°C"
    property string weatherCond: "Memuat..."
    property string weatherExtra: ""

    function wmoToInfo(code) {
        if (code === 0) return { icon: "󰖙", text: "Cerah" }
        if (code <= 3) return { icon: "󰖕", text: "Berawan" }
        if (code <= 48) return { icon: "󰖑", text: "Berkabut" }
        if (code <= 67) return { icon: "󰖗", text: "Hujan" }
        if (code <= 82) return { icon: "󰖖", text: "Hujan Deras" }
        return { icon: "󰖓", text: "Badai Petir" }
    }

    Process {
        id: weatherProc
        command: ["bash", "-c", "curl -s --max-time 6 'https://api.open-meteo.com/v1/forecast?latitude=-7.9797&longitude=112.6304&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&timezone=Asia%2FJakarta'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    let obj = JSON.parse(text.trim())
                    let c = obj.current
                    let info = popup.wmoToInfo(c.weather_code)
                    popup.weatherIcon = info.icon
                    popup.weatherTemp = Math.round(c.temperature_2m) + "°C"
                    popup.weatherCond = info.text
                    popup.weatherExtra = "󰖎 " + c.relative_humidity_2m + "%  •  󰖝 " + Math.round(c.wind_speed_10m) + " km/j"
                } catch (e) {
                    popup.weatherCond = "Offline / gagal muat"
                }
            }
        }
    }

    Timer {
        interval: 900000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: weatherProc.running = true
    }

    onOpenChanged: {
        if (open) {
            let now = new Date()
            viewYear = now.getFullYear()
            viewMonth = now.getMonth()
            weatherProc.running = true
        }
    }

    // Backdrop klik luar untuk auto-close
    MouseArea {
        anchors.fill: parent
        onClicked: popup.open = false
    }

    // Card Popup dengan animasi smooth
    Rectangle {
        id: card
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
            topMargin: Theme.barHeight + 6
        }
        width: 300
        height: contentCol.implicitHeight + 28
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        radius: 10
        opacity: popup.open ? 1 : 0
        scale: popup.open ? 1.0 : 0.94
        transformOrigin: Item.Top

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

            // Cuaca
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: weatherRow.implicitHeight + 16
                color: Theme.surface
                radius: Theme.radius

                RowLayout {
                    id: weatherRow
                    anchors { fill: parent; margins: 10 }
                    spacing: 12

                    Text {
                        text: popup.weatherIcon
                        color: Theme.text
                        font { family: Theme.fontFamily; pixelSize: 28 }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            spacing: 6
                            Text {
                                text: popup.weatherTemp
                                color: Theme.text
                                font { family: Theme.fontFamily; pixelSize: 15; bold: true }
                            }
                            Text {
                                text: popup.weatherCity
                                color: Theme.textMuted
                                font { family: Theme.fontFamily; pixelSize: 11 }
                            }
                        }

                        Text {
                            text: popup.weatherCond
                            color: Theme.text
                            font { family: Theme.fontFamily; pixelSize: 11 }
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: popup.weatherExtra
                            color: Theme.textMuted
                            font { family: Theme.fontFamily; pixelSize: 10 }
                            visible: popup.weatherExtra !== ""
                        }
                    }

                    Text {
                        text: "󰑐"
                        color: Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 14 }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                popup.weatherCond = "Memperbarui..."
                                weatherProc.running = true
                            }
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }

            // Header Kalender
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "󰅁"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 16 }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.changeMonth(-1)
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: popup.monthNames[popup.viewMonth] + " " + popup.viewYear
                    color: Theme.text
                    font { family: Theme.fontFamily; pixelSize: 13; bold: true }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "󰅂"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 16 }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.changeMonth(1)
                    }
                }
            }

            // Nama Hari
            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 4
                columnSpacing: 4

                Repeater {
                    model: popup.dayNames
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: index === 0 ? "#ef4444" : Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 10; bold: true }
                    }
                }
            }

            // Grid Tanggal
            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 4
                columnSpacing: 4

                Repeater {
                    model: 42
                    Rectangle {
                        property int dayNum: index - popup.firstDayOffset + 1
                        property bool isValidDay: dayNum >= 1 && dayNum <= popup.daysInMonth
                        property bool isToday: isValidDay && dayNum === popup.todayDate && popup.viewMonth === popup.todayMonth && popup.viewYear === popup.todayYear

                        Layout.fillWidth: true
                        height: 28
                        radius: Theme.radius
                        color: isToday ? Theme.accent : "transparent"
                        visible: isValidDay || index < 35

                        Text {
                            anchors.centerIn: parent
                            text: isValidDay ? dayNum : ""
                            color: isToday ? Theme.accentText : (index % 7 === 0 ? "#f87171" : Theme.text)
                            font {
                                family: Theme.fontFamily
                                pixelSize: 11
                                bold: isToday
                            }
                        }
                    }
                }
            }
        }
    }
}