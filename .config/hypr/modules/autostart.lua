-- modules/autostart.lua

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function ()
  hl.exec_cmd("uwsm app -- protonvpn-app")
  -- cliphist runs via its packaged systemd user service (cliphist.service)
end)
