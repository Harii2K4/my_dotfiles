-- zen mode: overrides applied on top of the normal config (must be applied last)
local M = {}

function M.apply()
    hl.config({
        animations = {
            enabled = false, -- Disable animations
        },
        -- Disable blur, shadow and window rounding
        decoration = {
            shadow = { enabled = false },
            blur = { enabled = false },
            rounding = 0,
            active_opacity = 1.0,
            inactive_opacity = 1.0,
            dim_inactive = false,
        }
    })
    hl.window_rule({
        -- every class with a transparency rule in windowrules.lua (obsidian has its own rule below)
        name = "zen-opaque",
        match = {
            class = "kitty|com.mitchellh.ghostty|xfce4-terminal|codium|thunar|org.gnome.Nautilus|dev.zed.Zed"
        },
        opacity = 1.0,
    })
    hl.window_rule({
        name = "obsidian-workspace-3",
        match = {
            class = "md.obsidian.Obsidian"
        },
        opacity = 1.0,
        workspace = "3 silent",

    })
end

return M
