-- modules/autostart.lua

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
  hl.exec_cmd("uwsm app -- protonvpn-app")
  hl.exec_cmd("uwsm app -a cliphist-text -- wl-paste --type text --watch cliphist store")
  hl.exec_cmd("uwsm app -a cliphist-image -- wl-paste --type image --watch cliphist store")
end)
