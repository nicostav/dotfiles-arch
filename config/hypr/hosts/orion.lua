-- Laptop (orion): single HiDPI display

---@module 'hl'

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.5,
})

-- AMD iGPU: hardware cursor works, so override the global software-cursor
-- fallback (needed for NVIDIA). Also unblocks direct scanout.
-- Tighter gaps to use the small panel better.
hl.config({
    cursor = {
        no_hardware_cursors = false,
    },
    general = {
        gaps_in  = 3,
        gaps_out = 10,
    },
})

-- Better scaling for Xwayland applications
hl.env("GDK_SCALE", "2")

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
