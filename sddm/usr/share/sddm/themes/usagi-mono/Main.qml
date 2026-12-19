import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#141414"

    property int sessionIndex: sessionModel.lastIndex
    property string errorMessage: ""

    // Background + Blur (sama dengan hyprlock)
    Image {
        id: bgImage
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    FastBlur {
        anchors.fill: bgImage
        source: bgImage
        radius: 48
        opacity: 0.75
    }

    Rectangle {
        anchors.fill: parent
        color: "#55141414"
    }

    // Jam & Tanggal di Tengah
    ColumnLayout {
        anchors {
            centerIn: parent
            verticalCenterOffset: -90
        }
        spacing: 6

        Text {
            id: clockText
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: "#e5e5e5"
            font {
                family: config.font || "JetBrainsMono Nerd Font"
                pixelSize: 68
                bold: true
            }
        }

        Text {
            id: dateText
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(new Date(), "dddd, dd MMMM yyyy")
            color: "#a3a3a3"
            font {
                family: config.font || "JetBrainsMono Nerd Font"
                pixelSize: 16
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                let now = new Date()
                clockText.text = Qt.formatTime(now, "HH:mm")
                dateText.text = Qt.formatDate(now, "dddd, dd MMMM yyyy")
            }
        }
    }

    // Form Login (Identik dengan input-field hyprlock)
    ColumnLayout {
        anchors {
            centerIn: parent
            verticalCenterOffset: 55
        }
        spacing: 10

        // Nama User
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: userModel.lastUser || "usagi"
            color: "#e5e5e5"
            font {
                family: config.font || "JetBrainsMono Nerd Font"
                pixelSize: 13
            }
        }

        // Input Password
        Rectangle {
            width: 260
            height: 44
            radius: 8
            color: "#dd141414"
            border.color: root.errorMessage !== "" ? "#f87171" : "#d9f5f5f5"
            border.width: 2

            TextInput {
                id: passwordInput
                anchors {
                    fill: parent
                    leftMargin: 14
                    rightMargin: 14
                }
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                echoMode: TextInput.Password
                color: "#e5e5e5"
                focus: true
                font {
                    family: config.font || "JetBrainsMono Nerd Font"
                    pixelSize: 14
                }

                Text {
                    anchors.centerIn: parent
                    text: "Password..."
                    color: "#737373"
                    font.italic: true
                    font.family: config.font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                    visible: passwordInput.text.length === 0
                }

                Keys.onReturnPressed: doLogin()
                Keys.onEnterPressed: doLogin()
            }
        }

        // Pesan Error Login
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.errorMessage
            color: "#f87171"
            font {
                family: config.font || "JetBrainsMono Nerd Font"
                pixelSize: 11
            }
            visible: root.errorMessage !== ""
        }
    }

    // Bawah Kiri: Pilihan Sesi (Hyprland, dll.)
    QQC2.ComboBox {
        id: sessionBox
        anchors {
            left: parent.left
            bottom: parent.bottom
            margins: 20
        }
        width: 180
        height: 34
        model: sessionModel
        textRole: "name"
        currentIndex: root.sessionIndex
        onActivated: index => root.sessionIndex = index

        background: Rectangle {
            color: "#cc141414"
            border.color: "#3a3a3a"
            border.width: 1
            radius: 6
        }
        contentItem: Text {
            text: sessionBox.displayText
            color: "#e5e5e5"
            verticalAlignment: Text.AlignVCenter
            leftPadding: 10
            font {
                family: config.font || "JetBrainsMono Nerd Font"
                pixelSize: 11
            }
        }
    }

    // Bawah Kanan: Tombol Power (Reboot / Shutdown)
    RowLayout {
        anchors {
            right: parent.right
            bottom: parent.bottom
            margins: 20
        }
        spacing: 10

        Rectangle {
            width: 34; height: 34; radius: 6
            color: "#cc141414"
            border.color: "#3a3a3a"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "󰜉"
                color: "#e5e5e5"
                font { family: config.font || "JetBrainsMono Nerd Font"; pixelSize: 15 }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        Rectangle {
            width: 34; height: 34; radius: 6
            color: "#cc141414"
            border.color: "#3a3a3a"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "󰐥"
                color: "#e5e5e5"
                font { family: config.font || "JetBrainsMono Nerd Font"; pixelSize: 15 }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }

    function doLogin() {
        root.errorMessage = ""
        let user = userModel.lastUser || "usagi"
        sddm.login(user, passwordInput.text, root.sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorMessage = "Password salah"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
    }
}