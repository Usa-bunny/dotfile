import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: popup
    property bool open: false
    property bool confirmClearAll: false

    visible: open
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"

    property var clipItems: []

    // Ambil daftar clipboard + ekstrak otomatis jika item berupa gambar
    Process {
        id: clipListProc
        command: ["bash", "-c",
            "mkdir -p /tmp/qs_clip; " +
            "cliphist list 2>/dev/null | head -n 25 | while IFS= read -r line; do " +
            "  id=$(printf '%s' \"$line\" | cut -f1); " +
            "  content=$(printf '%s' \"$line\" | cut -f2-); " +
            "  if echo \"$content\" | grep -qE '^\\[\\[ binary data .* (png|jpg|jpeg|webp|bmp)'; then " +
            "    img=\"/tmp/qs_clip/${id}.png\"; " +
            "    if [ ! -f \"$img\" ]; then printf '%s\\t%s\\n' \"$id\" \"$content\" | cliphist decode > \"$img\" 2>/dev/null; fi; " +
            "    printf '%s\\tIMG\\t%s\\t%s\\n' \"$id\" \"$img\" \"$content\"; " +
            "  else " +
            "    printf '%s\\tTXT\\t\\t%s\\n' \"$id\" \"$content\"; " +
            "  fi; " +
            "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n").filter(l => l.trim() !== "")
                let res = []
                for (let l of lines) {
                    let p = l.split("\t")
                    if (p.length >= 4) {
                        res.push({
                            id: p[0].trim(),
                            isImage: p[1].trim() === "IMG",
                            imgPath: p[2].trim(),
                            preview: p.slice(3).join(" ").trim()
                        })
                    }
                }
                popup.clipItems = res
            }
        }
    }

    onOpenChanged: {
        confirmClearAll = false
        if (open) clipListProc.running = true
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
        width: 340
        height: 430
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
                    text: "󰅌 Clipboard History"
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

            // List Item Clipboard
            ListView {
                id: clipListView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                model: popup.clipItems

                delegate: Rectangle {
                    width: clipListView.width
                    height: modelData.isImage ? 76 : 38
                    radius: Theme.radius
                    color: cardMouse.containsMouse ? "#303030" : Theme.surface

                    RowLayout {
                        anchors {
                            fill: parent
                            leftMargin: 10
                            rightMargin: 8
                        }
                        spacing: 8

                        // Area Klik Copy Ulang
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 8

                            Rectangle {
                                visible: modelData.isImage
                                width: 64
                                height: 58
                                radius: 4
                                color: "#1c1c1c"
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: modelData.isImage ? ("file://" + modelData.imgPath) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.preview
                                color: Theme.text
                                font { family: Theme.fontFamily; pixelSize: 11 }
                                elide: Text.ElideRight
                                maximumLineCount: modelData.isImage ? 2 : 1
                                wrapMode: modelData.isImage ? Text.Wrap : Text.NoWrap
                            }
                        }

                        // Tombol Hapus 1 Item
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 4
                            color: delMouse.containsMouse ? "#451a1a" : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "󰩺"
                                color: delMouse.containsMouse ? "#f87171" : Theme.textMuted
                                font { family: Theme.fontFamily; pixelSize: 13 }
                            }

                            MouseArea {
                                id: delMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    let safeId = modelData.id
                                    Quickshell.execDetached(["bash", "-c",
                                        "cliphist list | awk -F'\\t' '$1==\"" + safeId + "\"{print; exit}' | cliphist delete; " +
                                        "rm -f /tmp/qs_clip/" + safeId + ".png"
                                    ])
                                    // Langsung hapus dari UI supaya terasa instan
                                    popup.clipItems = popup.clipItems.filter(item => item.id !== safeId)
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: cardMouse
                        anchors {
                            top: parent.top
                            bottom: parent.bottom
                            left: parent.left
                            right: parent.right
                            rightMargin: 36
                        }
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            let safeId = modelData.id
                            Quickshell.execDetached(["bash", "-c",
                                "cliphist list | awk -F'\\t' '$1==\"" + safeId + "\"{print; exit}' | cliphist decode | wl-copy"
                            ])
                            popup.open = false
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "Riwayat clipboard kosong"
                    color: Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 11 }
                    visible: popup.clipItems.length === 0
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }

            // Footer: Hapus Semua + Peringatan Konfirmasi
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: popup.confirmClearAll ? "Yakin hapus semua?" : (popup.clipItems.length + " item")
                    color: popup.confirmClearAll ? "#f87171" : Theme.textMuted
                    font { family: Theme.fontFamily; pixelSize: 10; bold: popup.confirmClearAll }
                }

                Item { Layout.fillWidth: true }

                // Tombol Batal (saat mode konfirmasi)
                Rectangle {
                    visible: popup.confirmClearAll
                    height: 26
                    width: cancelTxt.implicitWidth + 14
                    radius: Theme.radius
                    color: Theme.surface
                    Text {
                        id: cancelTxt
                        anchors.centerIn: parent
                        text: "Batal"
                        color: Theme.text
                        font { family: Theme.fontFamily; pixelSize: 10 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.confirmClearAll = false
                    }
                }

                // Tombol Hapus Semua / Konfirmasi Ya
                Rectangle {
                    height: 26
                    width: clearAllTxt.implicitWidth + 16
                    radius: Theme.radius
                    color: popup.confirmClearAll ? "#dc2626" : Theme.surface
                    Text {
                        id: clearAllTxt
                        anchors.centerIn: parent
                        text: popup.confirmClearAll ? "Ya, Hapus" : "󰩺 Hapus Semua"
                        color: popup.confirmClearAll ? "#ffffff" : Theme.textMuted
                        font { family: Theme.fontFamily; pixelSize: 10; bold: popup.confirmClearAll }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!popup.confirmClearAll) {
                                popup.confirmClearAll = true
                            } else {
                                Quickshell.execDetached(["bash", "-c", "cliphist wipe && rm -rf /tmp/qs_clip/*"])
                                popup.clipItems = []
                                popup.confirmClearAll = false
                            }
                        }
                    }
                }
            }
        }
    }
}