import Quickshell
import Quickshell.Io
import QtQuick

// MPD via scripts/mpd_helper.py: no mpd-mpris/mpc on this system, so a
// long-lived helper subscribes to MPD `idle` events and emits JSON lines.
QtObject {
    id: root

    property string title: ""
    property string artist: ""
    property string album: ""
    property string state: "" // play | pause | stop
    property bool available: false
    signal updated

    function helperPath() {
        return Qt.resolvedUrl("../scripts/mpd_helper.py").toString().replace("file://", "");
    }

    function sendCmd(c) {
        Quickshell.execDetached(["python3", helperPath(), "cmd", c]);
    }

    function toggle() {
        if (state === "play")
            sendCmd("pause 1");
        else if (state === "pause")
            sendCmd("pause 0");
        else
            sendCmd("play");
    }

    function next() {
        sendCmd("next");
    }

    function previous() {
        sendCmd("previous");
    }

    property Process watchProc: Process {
        command: ["python3", root.helperPath(), "watch"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    var o = JSON.parse(line);
                    root.title = o.title || "";
                    root.artist = o.artist || "";
                    root.album = o.album || "";
                    root.state = o.state || "";
                    root.available = true;
                    root.updated();
                } catch (e) {
                }
            }
        }
        onExited: restartTimer.start()
    }

    property Timer restartTimer: Timer {
        interval: 3000
        onTriggered: {
            if (!root.watchProc.running)
                root.watchProc.running = true;
        }
    }

    Component.onCompleted: watchProc.running = true
}
