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

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"

    property string notePath: Quickshell.env("HOME") + "/.local/share/quickshell-notes.txt"
    property bool loaded: false

    Process {
        id: loadNoteProc
        command: ["bash", "-c", "cat '" + popup.notePath + "' 2>/dev/null || echo ''"]
        stdout: StdioCollector {
            onStreamFinished: {
                popup.loaded = false
                noteArea.text = text
                popup.loaded = true
            }
        }
    }

    function saveNote() {
        if (!popup.loaded) return
        let encoded = Qt.btoa(unescape(encodeURIComponent(noteArea.text)))
        Quickshell.execDetached(["bash", "-c",
            "mkdir -p \"$(dirname '" + popup.notePath + "')\" && echo '" + encoded + "' | base64 -d > '" + popup.notePath + "'"
        ])
    }

    // Auto-save otomatis 800ms setelah berhenti mengetik
    Timer {
        id: autoSaveTimer
        interval: 800
        onTriggered: popup.saveNote()
    }

    onOpenChanged: {
        if (open) {
            loadNoteProc.running = true
        } else {
            // Auto-save instan saat popup ditutup
            autoSaveTimer.stop()
            saveNote()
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
        width: 320
        height: 360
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

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰎞 Notepad"
                    color: Theme.text
                    font { family: Theme.fontFamily; pixelSize: 13; bold: true }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Auto-save"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10 }
                }
                Text {
                    text: "󰅖"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 14 }
                    Layout.leftMargin: 6
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.open = false
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radius
                color: Theme.surface
                border.color: Theme.border
                border.width: 1

                ScrollView {
                    anchors { fill: parent; margins: 6 }
                    clip: true

                    TextArea {
                        id: noteArea
                        placeholderText: "Tulis catatan di sini... (tersimpan otomatis)"
                        placeholderTextColor: Theme.textMuted
                        color: Theme.text
                        wrapMode: TextEdit.Wrap
                        background: null
                        font { family: Theme.fontFamily; pixelSize: 12 }
                        onTextChanged: {
                            if (popup.loaded) autoSaveTimer.restart()
                        }
                    }
                }
            }
        }
    }
}