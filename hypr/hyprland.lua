-- start apps on startup
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.local/bin/gtk-session-theme hyprland") -- xfce uses orchis, see ~/.config/autostart
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("vicinae server")
    hl.exec_cmd("qs -c ws7dock -d") -- dock for workspace 7
    -- hl.exec_cmd("hypridle") not needed if added to systemd service
end)

-- monitor settings for hyprland
hl.monitor(
    {
        output = "",
        mode = "preferred",
        position = "auto",
        scale = "auto"
    }

)
hl.config({
    input = {
        kb_options = "caps:escape",
        touchpad = {
            disable_while_typing = true,
            natural_scroll = true,
        }
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true
    },
    xwayland = {
        force_zero_scaling = true
    }
})
require("modules.colors")
require("modules.layouts")
require("modules.binds")
require("modules.workspacerules")
require("modules.windowrules")
require("modules.layerrules")
require("modules.env")
require("modules.effects")

-- zen overrides go last so they win over effects and window rules
if require("modules.mode").get() == "zen" then
    require("modules.zen").apply()
end
