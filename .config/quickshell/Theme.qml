import QtQuick

// Gruvbox Dark Hard, matched to kitty/current-theme.conf and Hyprland borders.
QtObject {
    readonly property color bg: "#1d2021"
    readonly property color bgBar: "#e61d2021"
    readonly property color fg: "#ebdbb2"
    readonly property color muted: "#a89984"
    readonly property color faint: "#928374"
    readonly property color empty: "#3c3836"
    readonly property color border: "#595959"
    readonly property color accent: "#fabd2f"
    readonly property color accent2: "#fe8019"
    readonly property color red: "#fb4934"
    readonly property color green: "#b8bb26"
    readonly property color blue: "#83a598"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int barHeight: 38
    readonly property int radius: 10
}
