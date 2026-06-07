hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 4,
        border_size = 2,
        snap = {
            enabled = true,
            respect_gaps = true,
        },
    },
    decoration = {
        rounding = 12,
        rounding_power = 7.0,
        active_opacity = 1.0,
        inactive_opacity = 0.8,
        dim_inactive = true,
        dim_strength = 0.3,

        shadow = {
            enabled = true,
            range = 25,
            render_power = 4,
            sharp = false,
            color = "rgba(00000077)",
            color_inactive = "rgba(00000044)",
            offset = { 2, 4 },
            scale = 0.98,
        },
    },
    dwindle = {
        -- follows the mouse
        force_split = 0,
        -- presevers the split directions and help us toggle them
        preserve_split = true,
        -- follows the mouse precisely for splits
        -- Dont know if i should use this or not
        -- smart_split = true,
    },
    scrolling = {
        fullscreen_on_one_column = true,
        column_width = 0.9,

    }
}

)
