import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

// One full-width reserved PanelWindow (Hyprland only honors exclusive zones
// on edge-spanning windows) containing three floating islands:
// workspaces | clock (true screen center) | status.
PanelWindow {
    id: root

    property var theme
    property var audio
    property var net
    property var mpd
    readonly property var numerals: ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
    property bool trayMenuPending: false

    function openTrayMenu(item, rightX, bottomY) {
        trayMenuOpener.menu = item.menu;
        trayMenu.relativeX = Math.max(8, rightX - trayMenu.implicitWidth);
        trayMenu.relativeY = bottomY;
        trayMenuPending = true;
        trayMenuTimer.restart();
    }

    function showTrayMenu() {
        trayMenuPending = false;
        trayMenuTimer.stop();
        trayMenu.visible = true;
    }

    function closeTrayMenu() {
        trayMenuPending = false;
        trayMenuTimer.stop();
        trayMenu.visible = false;
    }

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 8
    }
    implicitHeight: theme.barHeight
    exclusiveZone: theme.barHeight - 8
    color: "transparent"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    function powerMenu() {
        Quickshell.execDetached(["sh", "-c",
            "choice=$(printf 'Suspend\\nLogout\\nReboot\\nShutdown' | rofi -dmenu -p Power); " +
            "case \"$choice\" in Suspend) systemctl suspend;; Logout) uwsm stop;; Reboot) systemctl reboot;; Shutdown) systemctl poweroff;; esac"]);
    }

    // Minimize/restore the Proton VPN GUI.
    // NOTE: this Hyprland build's Lua dispatch shim rejects classic forms
    // like `dispatch workspace 2`; only hl.dsp.* table expressions parse.
    // window.move to a special workspace SHOWS it (no silent variant), so
    // minimizing is move + toggle_special to hide the overlay again.
    function toggleProton() {
        var target = null;
        var tls = Hyprland.toplevels.values;
        for (var i = 0; i < tls.length; i++) {
            var cls = (tls[i].lastIpcObject && tls[i].lastIpcObject.class) || "";
            var title = tls[i].title || "";
            if (cls.indexOf("proton.vpn") === 0 || title === "Proton VPN") {
                target = tls[i];
                break;
            }
        }
        if (!target) {
            console.log("toggleProton: no window, guarded launch");
            Quickshell.execDetached(["sh", "-c", "pgrep -f 'protonvpn-ap[p]' >/dev/null || uwsm app -- protonvpn-app"]);
            return;
        }
        var addr = target.lastIpcObject.address;
        var cur = Hyprland.focusedWorkspace;
        var ws = target.workspace;
        var wsName = ws ? ws.name : "";
        var onCurrent = !!(cur && ws && wsName === cur.name && ws.id === cur.id);
        var inSpecial = wsName === "special:proton";

        if (inSpecial && target.activated) {
            // Special overlay currently shown with Proton focused: hide it.
            console.log("toggleProton: hide special overlay");
            Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"proton\")");
        } else if (onCurrent) {
            // Visible here: park in special:proton, then hide the overlay.
            console.log("toggleProton: minimize to special");
            Hyprland.dispatch("hl.dsp.window.move({ workspace = \"special:proton\", window = \"address:" + addr + "\" })");
            Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"proton\")");
        } else {
            // Hidden in special or on another workspace: bring here + focus.
            console.log("toggleProton: restore to current workspace");
            Hyprland.dispatch("hl.dsp.window.move({ workspace = " + (cur ? cur.id : 1) + ", window = \"address:" + addr + "\" })");
            Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + addr + "\" })");
        }
    }

    // Testable/future keybind surface: `qs ipc call bar toggleProton|workspace N`
    IpcHandler {
        target: "bar"
        function toggleProton(): void {
            root.toggleProton();
        }
        function workspace(n: int): void {
            Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })");
        }
        function trayMenu(): void {
            if (trayMenu.visible) {
                root.closeTrayMenu();
                return;
            }
            var items = SystemTray.items.values;
            if (items.length)
                root.openTrayMenu(items[0], root.width - 12, 52);
        }
    }

    // ---- Left island: workspaces ----
    Rectangle {
        anchors {
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
        implicitWidth: leftRow.implicitWidth + 24
        implicitHeight: root.theme.barHeight
        radius: height / 2
        color: root.theme.bgBar
        border.width: 1
        border.color: root.theme.border

        RowLayout {
            id: leftRow
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 6

            Repeater {
                model: 10
                // Fixed 26px cell; the pill animates inside its own cell so
                // expansion can never slide under a neighboring cell.
                delegate: Item {
                    id: cell
                    required property int index
                    property var ws: {
                        var values = Hyprland.workspaces.values;
                        for (var i = 0; i < values.length; i++)
                            if (values[i].id === index + 1)
                                return values[i];
                        return null;
                    }
                    property bool isFocused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === index + 1

                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 20
                    z: isFocused ? 2 : 0

                    Rectangle {
                        anchors.centerIn: parent
                        height: 20
                        width: cell.isFocused ? 24 : (cell.ws !== null ? 18 : 8)
                        radius: height / 2
                        color: cell.isFocused ? root.theme.accent : root.theme.empty
                        opacity: cell.ws !== null || cell.isFocused ? 1 : 0.45

                        Behavior on width {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: parent.width > 12
                            text: root.numerals[cell.index]
                            color: cell.isFocused ? root.theme.bg : root.theme.fg
                            font.family: root.theme.fontFamily + ",Noto Sans CJK JP"
                            font.pixelSize: 12
                            font.bold: cell.isFocused
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + (cell.index + 1) + " })")
                    }
                }
            }
        }
    }

    // ---- Center island: clock, pinned to true screen center ----
    Rectangle {
        anchors.centerIn: parent
        implicitWidth: clockText.implicitWidth + 36
        implicitHeight: root.theme.barHeight
        radius: height / 2
        color: root.theme.bgBar
        border.width: 1
        border.color: root.theme.border

        Text {
            id: clockText
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "ddd dd MMM · HH:mm")
            color: root.theme.fg
            font.family: root.theme.fontFamily
            font.pixelSize: root.theme.fontSize + 1
            font.bold: true
        }
    }

    // ---- Right island: MPD, network/VPN, audio, tray, power ----
    Rectangle {
        id: rightIsland
        anchors {
            right: parent.right
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        implicitWidth: rightRow.implicitWidth + 24
        implicitHeight: root.theme.barHeight
        radius: height / 2
        color: root.theme.bgBar
        border.width: 1
        border.color: root.theme.border

        RowLayout {
            id: rightRow
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12

            Item {
                visible: mpd.available && mpd.title !== ""
                Layout.preferredWidth: mpdRow.implicitWidth
                Layout.preferredHeight: mpdRow.implicitHeight

                RowLayout {
                    id: mpdRow
                    anchors.fill: parent
                    spacing: 6

                    Text {
                        text: "\uf001"
                        color: mpd.state === "play" ? root.theme.accent : root.theme.muted
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize
                    }
                    Text {
                        text: (mpd.artist ? mpd.artist + " – " : "") + mpd.title
                        color: root.theme.fg
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize - 1
                        elide: Text.ElideRight
                        Layout.maximumWidth: 240
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mpd.toggle()
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0)
                            mpd.next();
                        else
                            mpd.previous();
                    }
                }
            }

            Item {
                Layout.preferredWidth: netRow.implicitWidth
                Layout.preferredHeight: netRow.implicitHeight

                RowLayout {
                    id: netRow
                    anchors.fill: parent
                    spacing: 5

                    Text {
                        text: net.connected ? (net.kind === "wifi" ? "\uf1eb" : "\uf0ac") : "\uf127"
                        color: net.connected ? root.theme.fg : root.theme.muted
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize
                    }
                    Text {
                        text: net.name
                        visible: net.kind === "wifi" && net.name !== ""
                        color: root.theme.muted
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize - 1
                        elide: Text.ElideRight
                        Layout.maximumWidth: 110
                    }
                    Text {
                        text: "\uf132"
                        visible: net.vpn
                        color: root.theme.accent2
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleProton()
                }
            }

            Item {
                Layout.preferredWidth: audioRow.implicitWidth
                Layout.preferredHeight: audioRow.implicitHeight

                RowLayout {
                    id: audioRow
                    anchors.fill: parent
                    spacing: 5

                    Text {
                        text: audio.muted || !audio.ready ? "\uf026" : (audio.volume < 0.5 ? "\uf027" : "\uf028")
                        color: audio.muted ? root.theme.red : root.theme.fg
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize
                    }
                    Text {
                        text: audio.ready ? Math.round(audio.volume * 100) + "%" : ""
                        color: root.theme.muted
                        font.family: root.theme.fontFamily
                        font.pixelSize: root.theme.fontSize - 1
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: audio.toggleMute()
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0)
                            audio.adjust(0.05);
                        else
                            audio.adjust(-0.05);
                    }
                }
            }

            RowLayout {
                spacing: 6
                visible: SystemTray.items.values.length > 0

                Repeater {
                    model: SystemTray.items.values
                    delegate: Item {
                        required property var modelData
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18

                        IconImage {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            implicitSize: 16
                            source: modelData.icon
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    var p = parent.mapToItem(rightIsland, mouse.x, mouse.y);
                                    var iconRight = rightIsland.x + p.x + (18 - mouse.x);
                                    var iconBottom = rightIsland.y + p.y + (18 - mouse.y);
                                    root.openTrayMenu(modelData, iconRight | 0, (iconBottom + 6) | 0);
                                } else {
                                    modelData.activate();
                                }
                            }
                        }
                    }
                }
            }

            Text {
                text: "\uf011"
                color: root.theme.fg
                font.family: root.theme.fontFamily
                font.pixelSize: root.theme.fontSize

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.powerMenu()
                }
            }
        }
    }

    // ---- Custom Gruvbox tray menu (replaces the Qt platform menu) ----
    QsMenuOpener {
        id: trayMenuOpener

        onChildrenChanged: {
            if (root.trayMenuPending && children.values.length > 0)
                root.showTrayMenu();
        }
    }

    Timer {
        id: trayMenuTimer
        interval: 1200
        onTriggered: {
            if (root.trayMenuPending)
                root.showTrayMenu();
        }
    }

    PopupWindow {
        id: trayMenu
        parentWindow: root
        visible: false
        grabFocus: true
        implicitWidth: 240
        implicitHeight: trayMenuCol.implicitHeight + 16
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: root.theme.bgBar
            border.width: 1
            border.color: root.theme.border

            ColumnLayout {
                id: trayMenuCol
                anchors.fill: parent
                anchors.margins: 8
                spacing: 2

                Repeater {
                    model: trayMenuOpener.children

                    delegate: Item {
                        id: entryItem
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: modelData.isSeparator ? 9 : 30

                        Rectangle {
                            visible: entryItem.modelData.isSeparator
                            anchors.centerIn: parent
                            width: parent.width
                            height: 1
                            color: root.theme.border
                        }

                        Rectangle {
                            visible: !entryItem.modelData.isSeparator
                            anchors.fill: parent
                            radius: 8
                            color: entryMouse.containsMouse && entryItem.modelData.enabled ? root.theme.empty : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Text {
                                    visible: entryItem.modelData.checkState === 2
                                    text: "✓"
                                    color: root.theme.accent
                                    font.family: root.theme.fontFamily
                                    font.pixelSize: root.theme.fontSize
                                }
                                IconImage {
                                    visible: entryItem.modelData.icon !== ""
                                    width: 16
                                    height: 16
                                    implicitSize: 16
                                    source: entryItem.modelData.icon
                                }
                                Text {
                                    text: entryItem.modelData.text
                                    color: entryItem.modelData.enabled ? root.theme.fg : root.theme.muted
                                    font.family: root.theme.fontFamily
                                    font.pixelSize: root.theme.fontSize
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    visible: entryItem.modelData.hasChildren
                                    text: "›"
                                    color: root.theme.muted
                                    font.family: root.theme.fontFamily
                                    font.pixelSize: root.theme.fontSize
                                }
                            }

                            MouseArea {
                                id: entryMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: entryItem.modelData.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                enabled: entryItem.modelData.enabled
                                onClicked: {
                                    if (entryItem.modelData.hasChildren) {
                                        entryItem.modelData.display(root, (trayMenu.relativeX + trayMenu.implicitWidth) | 0, (trayMenu.relativeY + entryItem.y) | 0);
                                    } else {
                                        entryItem.modelData.triggered();
                                        root.closeTrayMenu();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
