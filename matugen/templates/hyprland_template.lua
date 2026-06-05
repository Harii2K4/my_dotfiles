local primary = "{{colors.primary.default.rgb}}"
local outline = "{{colors.outline.default.rgb}}"
local error   = "{{colors.error.default.rgb}}"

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
