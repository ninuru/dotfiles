-- hyprland.lua

-- split-monitor-workspaces
package.path = package.path .. ";/home/schreider/IdeaProjects/split-monitor-workspaces/lua/?.lua"
local smw = require("split-monitor-workspaces")

local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "rofi -show drun"
local scriptsDir  = os.getenv("HOME") .. "/.config/hypr/scripts"


--------------------
---- MONITORS ----
--------------------

hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-8",  mode = "1920x1200@60", position = "3840x0", scale = 1 })
hl.monitor({ output = "DP-10", mode = "1920x1200@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@239.76Hz", position = "1920x0", scale = 1 })


--------------------
---- AUTOSTART ----
--------------------

hl.on("hyprland.start", function()
    -- Start waybar hidden by default; SUPER+SHIFT+B (SIGUSR1) toggles it visible
    hl.exec_cmd("waybar & (sleep 1 && killall -SIGUSR1 waybar) & (hyprpaper & sleep 5 && " .. scriptsDir .. "/random-wallpaper) & hypridle &")
    hl.exec_cmd("[workspace 1] firefox")
    hl.exec_cmd("[workspace 2] WITH_TMUX=1 " .. terminal)
    hl.exec_cmd("[workspace 3] discord")
    hl.exec_cmd("[workspace 3] rocketchat-desktop")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 0,

        col = {
            active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 0,
        rounding_power = 2,

        active_opacity   = 0.9,
        inactive_opacity = 0.8,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        blur = {
            enabled  = true,
            size     = 10,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = false,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default"       })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint"  })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint"  })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear"  })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear"  })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick"         })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint"  })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear"  })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear"  })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "de",
        kb_variant = "",
        kb_model   = "",
        kb_rules   = "",
        kb_options = "shift:both_capslock, caps:ctrl_modifier",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


------------------------------------------
---- SPLIT-MONITOR-WORKSPACES SETUP ----
------------------------------------------

smw.setup({
    workspace_count              = 10,
    monitor_priority             = { "eDP-1", "DP-8", "DP-10" },
    keep_focused                 = true,
    enable_persistent_workspaces = false,
})

-- Pin each workspace to its monitor without making them persistent.
-- Workspaces only exist when they have windows, so waybar shows no gaps.
for i = 1,  10 do hl.workspace_rule({ workspace = tostring(i),  monitor = "eDP-1"  }) end
for i = 11, 20 do hl.workspace_rule({ workspace = tostring(i),  monitor = "DP-8"   }) end
for i = 21, 30 do hl.workspace_rule({ workspace = tostring(i),  monitor = "DP-10"  }) end


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + T",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + PLUS",  hl.dsp.exec_cmd(terminal))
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
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(scriptsDir .. "/screenshot.sh --area"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(scriptsDir .. "/screenshot.sh --active"))

-- Recording
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprvoice toggle"))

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

-- Switch workspaces and move windows (per-monitor via smw)
for i = 1, smw.get_amount_of_workspaces() do
    local n = tostring(i)
    if n == "10" then n = "0" end
    hl.bind(mainMod .. " + " .. n,         smw.workspace(n))
    hl.bind(mainMod .. " + SHIFT + " .. n, smw.move_to_workspace(n))
end

-- Scroll through workspaces on current monitor
hl.bind(mainMod .. " + mouse_down", smw.cycle_workspaces("next"))
hl.bind(mainMod .. " + mouse_up",   smw.cycle_workspaces("prev"))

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


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "xwayland-video-bridge-fixes",
    match = { class = "xwaylandvideobridge" },
    no_initial_focus = true,
    no_focus         = true,
    no_anim          = true,
    no_blur          = true,
    max_size         = "1 1",
    opacity          = 0.0,
})

hl.window_rule({
    name  = "jetbrains-no-initial-focus",
    match = { class = "jetbrains-idea-ce", title = "^win(.*)" },
    no_initial_focus = true,
})

hl.window_rule({
    name  = "firefox_pip",
    match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
    size  = "800 450",
})

-- Browser windows started by the chrome-devtools MCP (screenshots, UI checks) go to the special workspace.
local function is_devtools_chrome(pid)
    if not pid or pid <= 0 then return false end
    local f = io.open("/proc/" .. pid .. "/cmdline", "rb")
    if not f then return false end
    local cmdline = f:read("*a") or ""
    f:close()
    return cmdline:find("chrome-devtools-mcp/chrome-profile", 1, true) ~= nil
end

hl.on("window.open", function(win)
    if type(win) ~= "table" and type(win) ~= "userdata" then return end
    if win.class ~= "google-chrome" then return end
    if win.workspace and win.workspace.special then return end
    if not is_devtools_chrome(win.pid) then return end
    hl.dispatch(hl.dsp.window.move({ workspace = "special", window = win, follow = false }))
end)
