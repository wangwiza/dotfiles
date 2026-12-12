-- modules/autostart.lua

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
  hl.exec_cmd("uwsm app -- quickshell")
  -- Proton probes for a StatusNotifierWatcher once at startup to decide
  -- tray/close-button behaviour; wait (fail-open, ~10s) for quickshell's
  -- watcher before launching it so the probe always succeeds.
  hl.exec_cmd("sh -c 'for i in $(seq 1 50); do gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.NameHasOwner org.kde.StatusNotifierWatcher 2>/dev/null | grep -q true && break; sleep 0.2; done; exec uwsm app -- protonvpn-app'")
end)
