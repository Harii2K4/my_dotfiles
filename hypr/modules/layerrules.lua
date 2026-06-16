hl.layer_rule({
    match = {
        namespace = "vicinae",
    },
    blur = true,
    dim_around = true,
    ignore_alpha = 0.5,
    animation = "slide up",

})
hl.layer_rule({
    match = {
        namespace = "rofi",
    },
    dim_around = true,
    ignore_alpha = 0.5,
    animation = "slide up",
    -- animation = "popin 40%",

})
-- no animation on ss(grimp and slurp)
hl.layer_rule({
    match = {
        namespace = "selection",
    },
    no_anim = true,
})
hl.layer_rule({
    match = {
        namespace = "^dms:(app-launcher|dash)$",
    },
    blur = true,
    ignore_alpha = 0.5,
    animation = "slide down",
})
hl.layer_rule({
    match = {
        namespace = "dms:spotlight",
    },
    blur = true,
    ignore_alpha = 0.5,
    animation = "slide up",
})
hl.layer_rule({
    match = {
        namespace = "^dms:(process-list-popout|notification-center-popout|battery|notification-center-modal)$",
    },
    -- no_anim = true
    animation = "popin 30%",
    ignore_alpha = 0.5,
    blur = true,
})
hl.layer_rule({
    match = {
        namespace = "dms:bar",
    },
    animation = "slide up",
})
