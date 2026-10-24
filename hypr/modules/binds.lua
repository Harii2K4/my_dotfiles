local mainMod = "SUPER"
-- ghostty in zen mode, kitty otherwise (the zen toggle reloads, so this is re-read)
local terminal = require("modules.mode").get() == "zen" and "ghostty" or "kitty"

local fileManager = "nautilus"


-- === Application Launchers ===
hl.bind(mainMod .. "+T", hl.dsp.exec_cmd(terminal), { description = "Open my set terminal " })
hl.bind(mainMod .. "+E", hl.dsp.exec_cmd(fileManager), { description = "Open my set file manager " })
hl.bind(mainMod .. "+S", hl.dsp.exec_cmd("spotify-launcher"), { description = "Open spotify" })
hl.bind(mainMod .. "+O", hl.dsp.exec_cmd("obsidian"), { description = "Open obsidian" })
hl.bind(mainMod .. "+Space", hl.dsp.exec_cmd("vicinae toggle"), { description = "Open vicinae launcher" })
hl.bind(mainMod .. "+SHIFT+slash", hl.dsp.exec_cmd("~/.config/hypr/scripts/keymaps_rofi.sh"),
    { description = "open hyprland keymaps" })
hl.bind(mainMod .. "+SHIFT+P", hl.dsp.exec_cmd("loginctl lock-session"),
    { description = "Lock the device" })
hl.bind(mainMod .. "+SHIFT+S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh"),
    { description = "Take a screenshot" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("hyprshutdown"), { description = "Log out of hyprland" })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"), { description = "Use the color picker" })
--dms keybinds
hl.bind(mainMod .. "+A", hl.dsp.exec_cmd("dms ipc call spotlight toggle"), { description = "Toggle spotlight launcher" })
hl.bind(mainMod .. "+N", hl.dsp.exec_cmd("dms ipc call notifications toggle"),
    { description = "Toggle notifications center" })
hl.bind(mainMod .. "+W", hl.dsp.exec_cmd("dms ipc call dankdash wallpaper"), { description = "Set wallpaper" })
hl.bind(mainMod .. "+comma", hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"), { description = "Open settings" })
hl.bind(mainMod .. "+SHIFT+T", hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"),
    { description = "Open the task Bar" })
hl.bind(mainMod .. "+A", hl.dsp.exec_cmd("dms ipc call spotlight toggle"), { description = "Toggle spotlight launcher" })
hl.bind(mainMod .. "+SHIFT+N", hl.dsp.exec_cmd("dms ipc call notepad toggle"))
hl.bind(mainMod .. "+Return", hl.dsp.exec_cmd("dms ipc call bar toggle name 'Main Bar'"),
    { description = "Toggle the dms bar" })

-- Window Management Bindings
hl.bind(mainMod .. "+Q", hl.dsp.window.close(), { description = "Close the current window" })
hl.bind(mainMod .. "+F", hl.dsp.window.float(), { description = "Float the current window" })
hl.bind(mainMod .. "+SHIFT+O", hl.dsp.window.set_prop({ window = "active", prop = "opaque", value = "toggle", }),
    { description = "Toggle Opacity of curr window" })

--removes the stretching of windows an sets them to pseudo-tiling
hl.bind(mainMod .. "+P", hl.dsp.window.pseudo(), { description = "Set the current window to pseudo-tiling" })
hl.bind(mainMod .. "+C", hl.dsp.window.center(), { description = "Center the current window when floating" })
hl.bind("CTRL+Return", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Toggle maximize the current window" })
hl.bind(mainMod .. "+ Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next({ floating = true })) -- Cycle to the next window
    hl.dispatch(hl.dsp.window.bring_to_top())                  -- Bring it to the top
end, { description = "Cycle to the floating windows " })

-- # Move focus with mainMod + arrow keys
hl.bind(mainMod .. "+H", hl.dsp.focus({ direction = "left" }), { description = "Move focus to the left" })
hl.bind(mainMod .. "+L", hl.dsp.focus({ direction = "right" }), { description = "Move focus to the right" })
hl.bind(mainMod .. "+K", hl.dsp.focus({ direction = "u" }), { description = "Move focus up" })
hl.bind(mainMod .. "+J", hl.dsp.focus({ direction = "d" }), { description = "Move focus down" })
--to move windows from one postion to another (doesnt swap creates it's own space)
hl.bind(mainMod .. "+SHIFT+H", hl.dsp.window.move({ direction = "left" }), { description = "Move window to the left" })
hl.bind(mainMod .. "+SHIFT+L", hl.dsp.window.move({ direction = "right" }), { description = "Move window to the right" })
hl.bind(mainMod .. "+SHIFT+J", hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })
hl.bind(mainMod .. "+SHIFT+K", hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
--swapping window postions
hl.bind(mainMod .. "+CTRL+H", hl.dsp.window.swap({ direction = "left" }),
    { description = "Swap window with window on the left" })
hl.bind(mainMod .. "+CTRL+L", hl.dsp.window.swap({ direction = "right" }),
    { description = "Swap window with window on the right" })
hl.bind(mainMod .. "+CTRL+J", hl.dsp.window.swap({ direction = "down" }),
    { description = "Swap window with window below" })
hl.bind(mainMod .. "+CTRL+K", hl.dsp.window.swap({ direction = "up" }), { description = "Swap window with window above" })
-- # Switch workspaces with mainMod + [0-9]
hl.bind(mainMod .. "+1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. "+2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. "+3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. "+4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. "+5", hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. "+6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. "+7", hl.dsp.focus({ workspace = 7 }))
hl.bind(mainMod .. "+8", hl.dsp.focus({ workspace = 8 }))
hl.bind(mainMod .. "+9", hl.dsp.focus({ workspace = 9 }))
hl.bind(mainMod .. "+0", hl.dsp.focus({ workspace = 10 }))

-- Move windows from one workspace to another
hl.bind(mainMod .. "+SHIFT+1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. "+SHIFT+2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. "+SHIFT+3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. "+SHIFT+4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. "+SHIFT+5", hl.dsp.window.move({ workspace = 5 }))
hl.bind(mainMod .. "+SHIFT+6", hl.dsp.window.move({ workspace = 6 }))
hl.bind(mainMod .. "+SHIFT+7", hl.dsp.window.move({ workspace = 7 }))
hl.bind(mainMod .. "+SHIFT+8", hl.dsp.window.move({ workspace = 8 }))
hl.bind(mainMod .. "+SHIFT+9", hl.dsp.window.move({ workspace = 9 }))
hl.bind(mainMod .. "+SHIFT+0", hl.dsp.window.move({ workspace = 10 }))

-- zoom this using the scroll wheel for some reason
-- dont know why the mainMod isnt working with string concatenation
local MAX_ZOOM = 3
local MIN_ZOOM = 1
local ZOOM_TOGGLE_FACTOR = 1.5

---@param offset number
---@return nil
local function zoom(offset)
    local current = hl.get_config("cursor.zoom_factor")
    if offset ~= nil then
        current = current + offset
    elseif current ~= MIN_ZOOM then
        current = MIN_ZOOM
    else
        current = ZOOM_TOGGLE_FACTOR
    end
    current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
    hl.config({ cursor = { zoom_factor = current } })
end

hl.bind("SUPER + mouse_up", function()
    zoom(0.5)
end, { description = "Zoom in using the scroll wheel up" })
hl.bind("SUPER + mouse_down", function()
    zoom(-0.5)
end, { description = "Zoom out using the scroll wheel down" })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. "+mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. "+mouse:273", hl.dsp.window.resize(), { mouse = true })
-- hl.bind(mainMod .. "+ALT_R", hl.dsp.window.drag(), { mouse = true })
-- hl.bind(mainMod .. "+ALT_L", hl.dsp.window.resize(), { mouse = true })

--  Laptop multimedia keys for volume and LCD brightness
--  XF stands for Xfree86 project later succeeded by X.org
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(" wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(" wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(" wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(" brightnessctl -e4 -n2 set 5%+"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(" brightnessctl -e4 -n2 set 5%-"))
hl.bind(mainMod .. "+equal", hl.dsp.exec_cmd("ddcutil --noverify setvcp 10 + 10"), { description = "Dell brightness up" })
hl.bind(mainMod .. "+minus", hl.dsp.exec_cmd("ddcutil --noverify setvcp 10 - 10"),
    { description = "Dell brightness down" })

--For playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))

-- Layout Bindings
hl.bind(mainMod .. "+up", hl.dsp.layout("togglesplit"), { description = "Toggle the split direction in dwindle layout" })
hl.bind(mainMod .. "+right", hl.dsp.layout("promote"),
    { description = "Promote a window to its own column in split layout" })
hl.bind(mainMod .. "+left", hl.dsp.layout("swapwithmaster"),
    { description = "Swap a window with the master window in master layout(picks the next window if on master)" })
-- rules only apply to an existing workspace when they're created, and the newest one wins,
-- so each press creates a fresh rule with the other layout
local ws2Dwindle = false
hl.bind(mainMod .. "+down", function()
    ws2Dwindle = not ws2Dwindle
    if ws2Dwindle then
        hl.workspace_rule({ workspace = "2", layout = "dwindle" })
    else
        hl.workspace_rule({ workspace = "2", layout = "scrolling", layout_opts = { direction = "right" } })
    end
end, { description = "Toggle workspace 2 between scrolling and dwindle layout" })


--zen mode

-- flips the saved mode and reloads; hyprland.lua applies zen on load (see modules/zen.lua)
hl.bind("SUPER + F1", function()
    local mode = require("modules.mode")
    mode.set(mode.get() == "zen" and "normal" or "zen")
    hl.exec_cmd("hyprctl reload")
end, { description = "Toggle zen mode" })
