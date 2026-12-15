-- modules/keybinds.lua

-- Set programs that you use
local terminal    = "foot"
local fileManager = "foot -e yazi"
local menu        = "rofi -show run"
local clipboardHistory = 'cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy'
local browser = "librewolf"
local music   = "foot --title=rmpc -e rmpc"
local powerMenu = "~/.config/rofi/powermenu.sh"

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more

-- Applications
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("uwsm app -- " .. terminal))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("uwsm app -- " .. fileManager))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("uwsm app -- " .. browser))
hl.bind(mainMod .. " + M",      hl.dsp.exec_cmd("uwsm app -- " .. music))
hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd(clipboardHistory))

-- Window state
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + Space",     hl.dsp.window.float())
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Move focus with mainMod + HJKL and mainMod + arrow keys
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Move active window with mainMod + CTRL + arrows, resize with mainMod + SHIFT + arrows
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -10, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0, y = -10, relative = true }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0, y = 10, relative = true }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Session
hl.bind(mainMod .. " + Escape",  hl.dsp.exec_cmd(powerMenu))
hl.bind("CTRL + ALT + Delete",   hl.dsp.exec_cmd("uwsm stop"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())

-- Multimedia keys for volume (wpctl); the pulseaudio module in the
-- bar reflects changes.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })

-- Apex 7 button under the volume wheel: firmware emits play/pause on a single
-- click, next on a double click, and prev on a triple click (keycodes 164/163/165).
-- rmpc talks directly to MPD over its socket; no running rmpc instance needed.
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("rmpc togglepause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("rmpc next"),        { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("rmpc prev"),        { locked = true })


-- Region: clipboard only
hl.bind("Print", hl.dsp.exec_cmd(
    'grim -g "$(slurp)" - | wl-copy && ' ..
    'notify-send -t 1000 "Screenshot" "Copied region to clipboard"'
))

-- Full screen: save and copy
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(
    'mkdir -p "$(xdg-user-dir PICTURES)/Screenshots" && ' ..
    'grim - | tee >(wl-copy) > "$(xdg-user-dir PICTURES)/Screenshots/Screenshot-$(date +%F_%H-%M-%S).png" && ' ..
    'notify-send -t 1000 "Screenshot" "Saved and copied full screenshot"'
))
