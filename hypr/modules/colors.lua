local primary = "rgb(169, 199, 255)"
local outline = "rgb(140, 145, 156)"
local error   = "rgb(255, 180, 171)"

hl.config({
    general = {
        col = {
            active_border   = primary,
            inactive_border = outline
        },
    },
    group = {
        col = {
            border_active          = primary,
            border_inactive        = outline,
            border_locked_active   = error,
            border_locked_inactive = outline
        },
        groupbar = {
            col = {
                active          = primary,
                inactive        = outline,
                locked_active   = error,
                locked_inactive = outline
            }
        }
    }
})
