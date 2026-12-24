package.path = package.path .. ";./?.lua;./?/init.lua"
local smw = require("hypr.plugins.split-monitor-workspaces")
smw.setup({
    workspace_count              = 10,
    monitor_priority             = { "DP-1", "HDMI-A-2" },
    keep_focused                 = false,
    enable_notifications         = false,
    enable_persistent_workspaces = false,
    enable_wrapping              = true,
    link_monitors                = false,
})

hl.config({
    plugin = {
        overview = {
            panelColor                = "#1e1e2e",
            panelBorderColor          = "#bfb4ba",
            workspaceActiveBackground = "rgba(49, 50, 68, 0.8)",
            workspaceActiveBorder     = "#bfb4ba",
            onBottom                  = false,
            autoDrag                  = true,
        }
    }
})
