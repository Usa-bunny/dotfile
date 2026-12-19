pragma Singleton
import QtQuick

QtObject {
    readonly property color bg: "#ee141414"
    readonly property color surface: "#262626"
    readonly property color border: "#3a3a3a"
    readonly property color text: "#e5e5e5"
    readonly property color textMuted: "#a3a3a3"
    readonly property color accent: "#f5f5f5"
    readonly property color accentText: "#141414"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int barHeight: 34
    readonly property int radius: 6
}