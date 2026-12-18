-- modules/keybinds.lua

-- Set programs that you use
local terminal    = "foot"
local fileManager = "foot -e yazi"
local menu        = "rofi -show run"
local clipboardHistory = 'cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy'
local browser = "librewolf"
local email = "thunderbird"
local music   = "foot --title=rmpc -e rmpc"
local powerMenu = "~/.config/rofi/powermenu.sh"
local cheatsheet = "~/.config/hypr/scripts/cheatsheet.sh"

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more

-- Applications
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("uwsm app -- " .. terminal), { description = "Terminal" })
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd("uwsm app -- " .. menu), { description = "Application launcher (rofi run)" })
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("uwsm app -- " .. fileManager), { description = "File manager (yazi)" })
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("uwsm app -- " .. browser), { description = "Browser (librewolf)" })
hl.bind(mainMod .. " + M",      hl.dsp.exec_cmd("uwsm app -- " .. music), { description = "Music (rmpc)" })
hl.bind(mainMod .. " + T",      hl.dsp.exec_cmd("uwsm app -- " .. email), { description = "Email (thunderbird)"})
hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd(clipboardHistory), { description = "Clipboard history" })

-- Window state
hl.bind(mainMod .. " + Q",         hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill(), { description = "Force kill window (SIGKILL)" })
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen(), { description = "Fullscreen" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximize (pseudo-fullscreen)" })
hl.bind(mainMod .. " + Space",     hl.dsp.window.float(), { description = "Toggle floating" })
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo(), { description = "Toggle pseudo-tile" })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.layout("togglesplit"), { description = "Toggle split (dwindle)" })    -- dwindle only

-- Move focus with mainMod + HJKL and mainMod + arrow keys
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }), { description = "Focus down" })
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

-- Move active window with mainMod + CTRL + arrows, resize with mainMod + SHIFT + arrows
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })
hl.bind(mainMod .. " + CTRL + H",  hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind(mainMod .. " + CTRL + K",    hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mainMod .. " + CTRL + J",  hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { description = "Resize window left" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { description = "Resize window right" })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { description = "Resize window up" })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { description = "Resize window down" })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}), { description = "Workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }), { description = "Move window to workspace " .. i })
end

-- Cycle through existing workspaces (skips empty ones)
hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace (cycle existing)" })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace (cycle existing)" })

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"), { description = "Toggle special workspace (scratchpad)" })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), { description = "Move window to special workspace" })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Utilities
hl.bind(mainMod .. " + slash",  hl.dsp.exec_cmd(cheatsheet), { description = "Keybind cheatsheet" })
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd("rofimoji --action type"), { description = "Emoji picker" })
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("~/.config/waybar/scripts/dnd.sh toggle"), { description = "Toggle Do Not Disturb" })

-- Session
hl.bind(mainMod .. " + Escape",  hl.dsp.exec_cmd(powerMenu), { description = "Session menu (power menu)" })
hl.bind("CTRL + ALT + Delete",   hl.dsp.exec_cmd("uwsm stop"), { description = "Stop session (uwsm stop)" })
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config(), { description = "Reload config" })

-- Multimedia keys for volume (wpctl); the pulseaudio module in the
-- bar reflects changes.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true, description = "Mute output" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true, description = "Mute microphone" })

-- Apex 7 button under the volume wheel: firmware emits play/pause on a single
-- click, next on a double click, and prev on a triple click (keycodes 164/163/165).
-- rmpc talks directly to MPD over its socket; no running rmpc instance needed.
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("rmpc togglepause"), { locked = true, description = "Play/pause" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("rmpc next"),        { locked = true, description = "Next track" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("rmpc prev"),        { locked = true, description = "Previous track" })


-- Region: annotate in satty, then choose to save and/or copy.
-- save location and copy command are set in ~/.config/satty/config.toml
hl.bind("Print", hl.dsp.exec_cmd(
    'mkdir -p "$(xdg-user-dir PICTURES)/screenshots" && ' ..
    'geom="$(slurp)" && [ -n "$geom" ] && ' ..
    'grim -g "$geom" -t ppm - | satty --filename -'
), { description = "Screenshot region (satty)" })

-- Full screen: save and copy
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(
    'mkdir -p "$(xdg-user-dir PICTURES)/screenshots" && ' ..
    'grim - | tee >(wl-copy) > "$(xdg-user-dir PICTURES)/screenshots/screenshot-$(date +%F_%H-%M-%S).png" && ' ..
    'notify-send -t 1000 "Screenshot" "Saved and copied full screenshot"'
), { description = "Screenshot full screen to file and clipboard" })
