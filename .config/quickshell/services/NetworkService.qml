import Quickshell
import Quickshell.Io
import QtQuick

// Network + ProtonVPN state from NetworkManager. Quickshell's Networking
// service does not surface the proton0 WireGuard device, but nmcli does:
// "ProtonVPN CA#98:wireguard:activated" appears while the VPN is up.
QtObject {
    id: root

    property string kind: "none" // wifi | wired | none
    property string name: ""
    property bool vpn: false
    property bool connected: false
    signal updated

    function refresh() {
        if (!getProc.running)
            getProc.running = true;
    }

    property Process getProc: Process {
        command: ["nmcli", "-t", "-f", "NAME,TYPE,STATE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                var kind = "none";
                var name = "";
                var vpn = false;
                var lines = this.text.split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split(":");
                    if (parts.length < 3)
                        continue;
                    var state = parts[parts.length - 1];
                    var type = parts[parts.length - 2];
                    var connName = parts.slice(0, parts.length - 2).join(":").replace(/\\:/g, ":");
                    if (state !== "activated")
                        continue;
                    if (type === "wireguard")
                        vpn = true;
                    else if (type === "802-11-wireless") {
                        kind = "wifi";
                        name = connName;
                    } else if (type === "ethernet" && kind === "none") {
                        kind = "wired";
                        name = connName;
                    }
                }
                var changed = kind !== root.kind || name !== root.name || vpn !== root.vpn || (kind !== "none") !== root.connected;
                root.kind = kind;
                root.name = name;
                root.vpn = vpn;
                root.connected = kind !== "none";
                if (changed)
                    root.updated();
            }
        }
    }

    property Timer poll: Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
