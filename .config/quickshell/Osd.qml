import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

// Volume OSD pill, bottom-center. Shown on audio changes (poll-detected)
// and instantly via IPC from the media-key binds: `qs ipc call osd show`.
PanelWindow {
    id: root

    property var theme
    property var audio
    property bool _seenFirst: false

    anchors {
        bottom: true
        left: true
        right: true
    }
    margins {
        bottom: 24
    }
    implicitHeight: 52
    exclusiveZone: -1
    color: "transparent"
    mask: Region {}

    function show() {
        pill.opacity = 1;
        hideTimer.restart();
    }

    IpcHandler {
        target: "osd"
        function show(): void {
            root.show();
        }
    }

    Connections {
        target: root.audio
        function onUpdated() {
            if (!root._seenFirst) {
                root._seenFirst = true;
                return;
            }
            root.audio.refresh();
            root.show();
        }
    }

    Timer {
        id: hideTimer
        interval: 1600
        onTriggered: pill.opacity = 0
    }

    Item {
        anchors.fill: parent

        Rectangle {
            id: pill
            anchors.centerIn: parent
            width: 250
            height: 44
            radius: 22
            color: theme.bgBar
            border.width: 1
            border.color: theme.border
            opacity: 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 180
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                Text {
                    text: audio.muted ? "\uf026" : (audio.volume < 0.5 ? "\uf027" : "\uf028")
                    color: audio.muted ? theme.red : theme.fg
                    font.family: theme.fontFamily
                    font.pixelSize: theme.fontSize + 2
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 6
                    radius: 3
                    color: theme.empty

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        height: 6
                        radius: 3
                        width: parent.width * (audio.muted ? 0 : Math.min(1, audio.volume))
                        color: audio.muted ? theme.red : theme.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: 120
                            }
                        }
                    }
                }

                Text {
                    text: audio.muted ? "mute" : Math.round(audio.volume * 100) + "%"
                    color: theme.fg
                    font.family: theme.fontFamily
                    font.pixelSize: theme.fontSize
                    Layout.preferredWidth: 42
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
