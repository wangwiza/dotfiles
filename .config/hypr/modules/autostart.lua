-- modules/autostart.lua

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
  hl.exec_cmd("uwsm app -- protonvpn-app")
end)
