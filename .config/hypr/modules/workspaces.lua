package.path = package.path .. ";/home/schreider/IdeaProjects/split-monitor-workspaces/lua/?.lua"
local smw = require("split-monitor-workspaces")
local mainMod = require("modules.apps").mainMod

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
