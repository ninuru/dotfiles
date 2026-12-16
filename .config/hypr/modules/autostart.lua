local apps = require("modules.apps")
local terminal   = apps.terminal
local scriptsDir = apps.scriptsDir

hl.on("hyprland.start", function()
    -- Start waybar hidden by default; SUPER+SHIFT+B (SIGUSR1) toggles it visible
    hl.exec_cmd("waybar & (sleep 1 && killall -SIGUSR1 waybar) & (hyprpaper & sleep 5 && " .. scriptsDir .. "/random-wallpaper) & hypridle &")
    hl.exec_cmd("[workspace 1] firefox")
    hl.exec_cmd("[workspace 2]" .. terminal)
    hl.exec_cmd("[workspace 3] discord")
    hl.exec_cmd("[workspace 3] rocketchat-desktop")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("librepods")
end)

