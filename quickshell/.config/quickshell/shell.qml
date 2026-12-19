import Quickshell
import QtQuick
import QtQuick.Layouts
import "components"
import "bar"
import "popups"

ShellRoot {
    ControlCenter { id: controlCenter }
    CalendarWeather { id: calendarWeather }
    MediaPopup { id: mediaPopup }
    ClipboardPopup { id: clipboardPopup }
    NotesPopup { id: notesPopup }
    SystemDiag { id: systemDiag }
    WallpaperPopup { id: wallpaperPopup }

    function closeAllExcept(except) {
        if (except !== "control") controlCenter.open = false
        if (except !== "calendar") calendarWeather.open = false
        if (except !== "media") mediaPopup.open = false
        if (except !== "clipboard") clipboardPopup.open = false
        if (except !== "notes") notesPopup.open = false
        if (except !== "diag") systemDiag.open = false
        if (except !== "wallpaper") wallpaperPopup.open = false
    }

    PanelWindow {
        id: bar
        anchors { top: true; left: true; right: true }
        implicitHeight: Theme.barHeight
        color: Theme.bg

        Rectangle {
            anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
            height: 1
            color: Theme.border
        }

        // KIRI
        RowLayout {
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: 16
            }
            spacing: 12

            Workspaces {}

            MediaMini {
                onToggleMediaPopup: {
                    closeAllExcept("media")
                    mediaPopup.open = !mediaPopup.open
                }
            }
        }

        // TENGAH
        Clock {
            anchors.centerIn: parent
            onToggleCalendar: {
                closeAllExcept("calendar")
                calendarWeather.open = !calendarWeather.open
            }
        }

        // KANAN
        RowLayout {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: 16
            }
            spacing: 14

            ToolsMini {
                onOpenClipboard: {
                    closeAllExcept("clipboard")
                    clipboardPopup.open = !clipboardPopup.open
                }
                onOpenNotes: {
                    closeAllExcept("notes")
                    notesPopup.open = !notesPopup.open
                }
                onOpenDiag: {
                    closeAllExcept("diag")
                    systemDiag.open = !systemDiag.open
                }
                onOpenWallpaper: {
                    closeAllExcept("wallpaper")
                    wallpaperPopup.open = !wallpaperPopup.open
                }
            }

            SystemTray {
                onToggleControlCenter: {
                    closeAllExcept("control")
                    controlCenter.open = !controlCenter.open
                }
            }
        }
    }
}