local smw  = require("split-monitor-workspaces")
local apps = require("modules.apps")
local terminal, fileManager, menu, scriptsDir, mainMod = apps.terminal, apps.fileManager, apps.menu, apps.scriptsDir, apps.mainMod

local terminal_prompt = terminal .. " --temp"

hl.bind(mainMod .. " + T",     hl.dsp.exec_cmd(terminal_prompt))
hl.bind(mainMod .. " + PLUS",  hl.dsp.exec_cmd(terminal_prompt))
hl.bind(mainMod .. " + Q",     hl.dsp.window.close())
hl.bind(mainMod .. " + E",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + B",     hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + F",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R",     hl.dsp.exec_cmd("killall waybar; waybar &"))
hl.bind(mainMod .. " + C",     hl.dsp.exec_cmd("hyprpicker | wl-copy"))
hl.bind(mainMod .. " + L",     hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + V",     hl.dsp.exec_cmd("cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + W",     hl.dsp.exec_cmd(scriptsDir .. "/random-wallpaper"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(scriptsDir .. "/random-wallpaper --random"))

-- Toggle waybar visibility (SIGUSR1 flips its show/hide state)
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("killall -SIGUSR1 waybar"))

-- Fullscreen
hl.bind(mainMod .. " + RETURN",         hl.dsp.window.fullscreen({ mode = 1 }))
hl.bind(mainMod .. " + SHIFT + RETURN", hl.dsp.window.fullscreen({ mode = 0 }))

-- Cycle windows: focus next, bring to top
hl.bind(mainMod .. " + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end)

-- Screenshots
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --freeze --silent -o " .. os.getenv("HOME") .. "/Pictures/Screenshots -- " .. scriptsDir .. "/capture-notify"))
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd(scriptsDir .. "/record-gif"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(scriptsDir .. "/screenshot.sh --active"))

-- Recording
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprvoice toggle"))

hl.bind(mainMod .. " + ALT + O", hl.dsp.exec_cmd("librepods-ctl noise:off"))
hl.bind(mainMod .. " + ALT + A", hl.dsp.exec_cmd("librepods-ctl noise:anc"))
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("librepods-ctl noise:transparency"))
hl.bind(mainMod .. " + ALT + D", hl.dsp.exec_cmd("librepods-ctl noise:adaptive"))

-- Toggle window transparency
local opacity_opaque = false  -- starts transparent (matches decoration config above)
hl.bind(mainMod .. " + O", function()
    if opacity_opaque then
        hl.config({ decoration = { active_opacity = 0.9, inactive_opacity = 0.8 } })
    else
        hl.config({ decoration = { active_opacity = 1.0, inactive_opacity = 1.0 } })
    end
    opacity_opaque = not opacity_opaque
end)

-- Move focus
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left"  }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up"    }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down"  }))

-- Collect all windows onto the current monitor's workspaces (useful when external monitors disconnect).
-- Maps each window to its equivalent workspace index on this monitor:
-- ws 11 → 1, ws 21 → 1, ws 12 → 2, ws 22 → 2, etc.
local function grab_all_workspaces()
    local ws_count = smw.get_amount_of_workspaces()
    for _, win in ipairs(hl.get_windows()) do
        if win.workspace and not win.workspace.special then
            local ws_num = tonumber(win.workspace.name)
            if ws_num then
                local target = tostring(((ws_num - 1) % ws_count) + 1)
                hl.dispatch(hl.dsp.window.move({ workspace = target, window = win, follow = false }))
            end
        end
    end
end

hl.bind(mainMod .. " + SHIFT + M", function() grab_all_workspaces() end)

-- Focus monitor (SUPER + , / SUPER + .)
local function focus_monitor(delta)
    local monitors = hl.get_monitors()
    local active   = hl.get_active_monitor()
    if not active or #monitors < 2 then return end
    local idx = 1
    for i, m in ipairs(monitors) do
        if m.id == active.id then idx = i; break end
    end
    local target = monitors[((idx - 1 + delta) % #monitors) + 1]
    local ws = hl.get_active_workspace(target)
    if ws then hl.dispatch(hl.dsp.focus({ workspace = ws.name })) end
end

local function move_window_to_monitor(delta)
    local monitors = hl.get_monitors()
    local active   = hl.get_active_monitor()
    if not active or #monitors < 2 then return end
    local idx = 1
    for i, m in ipairs(monitors) do
        if m.id == active.id then idx = i; break end
    end
    local target = monitors[((idx - 1 + delta) % #monitors) + 1]
    local ws = hl.get_active_workspace(target)
    if ws then hl.dispatch(hl.dsp.window.move({ workspace = ws.name })) end
end

hl.bind(mainMod .. " + COMMA",        function() focus_monitor(-1)        end)
hl.bind(mainMod .. " + PERIOD",       function() focus_monitor(1)         end)
hl.bind(mainMod .. " + SHIFT + COMMA",  function() move_window_to_monitor(-1) end)
hl.bind(mainMod .. " + SHIFT + PERIOD", function() move_window_to_monitor(1)  end)

-- Move/resize windows with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Lid switch
hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("hyprlock --immediate"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("hyprlock --immediate"), { locked = true })

