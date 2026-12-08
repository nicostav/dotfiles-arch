-- Desktop (odysseus): three monitors

---@module 'hl'

hl.monitor({
    output    = "DP-1",
    mode      = "2560x1440@75",
    position  = "0x-600",
    scale     = 1,
    transform = 1,
})

hl.monitor({
    output   = "DP-3",
    mode     = "2560x1440@144",
    position = "1440x0",
    scale    = 1,
})

hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "4000x180",
    scale    = 1,
})

hl.workspace_rule({
    workspace = "1",
    monitor   = "DP-3",
    default   = true,
})

for _, ws in ipairs({ "4", "5", "6", "7", "8", "9" }) do
    hl.workspace_rule({
        workspace = ws,
        monitor   = "DP-3",
    })
end

hl.workspace_rule({
    workspace = "3",
    monitor   = "DP-1",
    default   = true,
})

hl.workspace_rule({
    workspace = "2",
    monitor   = "HDMI-A-1",
    default   = true,
})
