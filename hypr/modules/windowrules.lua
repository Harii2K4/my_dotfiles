local opacity = "0.8 0.7 override"
local fileManager = "org.gnome.Nautilus"

hl.window_rule({
    name = "workspace-7-float",
    match = {
        workspace = "7",
    },
    float = true,
    fullscreen = false,
    center = true,
    size = { "(monitor_w*0.5)", "(monitor_h*0.5)" }


})


hl.window_rule({
    name = "float-file-pickers",
    match = {
        title = "^(Open File|Open|Save|Save as|Export|Import|Choose File|Rename)",
        class = "^(.*)$"
    },
    center = true,
    float = true,
    size = { "(monitor_w*0.6)", "(monitor_h*0.5)" },
    animation = "gnome",
    -- animation = "popin 50%",
})
hl.window_rule({
    name = "blur-ghostty",
    match = {
        class = "com.mitchellh.ghostty"
    },
    opacity = opacity,
})

hl.window_rule({
    name = "spotify-workspace-4",
    match = {
        class = "Spotify"
    },
    center = true,
    float = true,
    maximize = true,
    workspace = "4 silent",

})

hl.window_rule({
    name = "obsidian-workspace-3",
    match = {
        class = "obsidian"
    },
    opacity = opacity,
    workspace = "3 silent",

})
hl.window_rule {
    name = "blur-vscodium",
    match = {
        class = "(codium)"
    },
    opacity = opacity

}
hl.window_rule {
    name = "blur-filemanager",
    match = {
        class = fileManager
    },
    opacity = opacity

}
hl.window_rule {
    name = "blur-zed",
    match = {
        class = "dev.zed.Zed"

    },
    opacity = opacity

}
hl.window_rule({
    name = "application-file-pickers-float",
    match = {
        class = "xdg-desktop-portal-hyprland|Xdg-desktop-portal-hyprland"
    },
    float = true,
    center = true

})
hl.window_rule({
    name = "application-file-pickers-float",
    match = {
        class = "xdg-desktop-portal-gtk|Xdg-desktop-portal-gtk"
    },
    float = true,
    center = true,

})


hl.window_rule({
    name = "suppress-maximize-events",
    suppress_event = "maximize",
    match = {
        class = ".*"
    },
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
    },
    no_focus = true
})

hl.window_rule({
    name = "move-hyprland-run",
    match = {
        class = "hyprland-run"
    },
    move = { 20, "monitor_h - 120" },
    float = true
})
