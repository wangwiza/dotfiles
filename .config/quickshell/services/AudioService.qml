import Quickshell
import Quickshell.Io
import QtQuick

// Audio via wpctl: Quickshell 0.3.2's Pipewire.defaultAudioSink.audio stays
// at 0 without a PwObject bind type (removed in 0.3), while the media-key
// binds already use wpctl, so poll + refresh-after-set is deterministic.
QtObject {
    id: root

    property real volume: 0
    property bool muted: false
    property bool ready: false
    signal updated

    function refresh() {
        if (!getProc.running)
            getProc.running = true;
    }

    function setVolume(v) {
        var clamped = Math.max(0, Math.min(1, v));
        cmdProc.command = ["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", clamped.toFixed(2)];
        cmdProc.running = true;
    }

    function adjust(delta) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        cmdProc.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        cmdProc.running = true;
    }

    property Process getProc: Process {
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                var m = data.match(/Volume:\s*([\d.]+)(\s*\[MUTED\])?/);
                if (m) {
                    var nv = parseFloat(m[1]);
                    var nm = !!m[2];
                    if (!root.ready || nv !== root.volume || nm !== root.muted) {
                        root.volume = nv;
                        root.muted = nm;
                        root.ready = true;
                        root.updated();
                    }
                }
            }
        }
    }

    property Process cmdProc: Process {
        onExited: (code, status) => root.refresh()
    }

    property Timer poll: Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
