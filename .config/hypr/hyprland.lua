-- Migrated from the old hyprlang (.conf) format to Hyprland 0.55+'s Lua config.
-- https://wiki.hypr.land/Configuring/Start/

----------------------------------------------------
-- MONITORS
----------------------------------------------------
require("monitors")

----------------------------------------------------
-- MY PROGRAMS
-- Left as globals (no "local") so keybindings.lua can use them too.
----------------------------------------------------
terminal    = "kitty"
fileManager = "dolphin"
menu        = "rofi -show drun -n"

----------------------------------------------------
-- ENVIRONMENT VARIABLES
-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
----------------------------------------------------
hl.env("XCURSOR_THEME", "Skyrim-by-ru5tyshark-cursors") -- old config was missing a comma here; fixed
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Skyrim-by-ru5tyshark-cursors")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("GTK_THEME", "Adwaita:dark")

----------------------------------------------------
-- PERMISSIONS
-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Note: permission changes require a Hyprland restart, not just a reload
----------------------------------------------------
-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

----------------------------------------------------
-- AUTOSTART
----------------------------------------------------
require("autostart")

----------------------------------------------------
-- LOOK AND FEEL
----------------------------------------------------
require("lookandfeel")

----------------------------------------------------
-- INPUT
----------------------------------------------------
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "pc105",
        kb_options = "",
        kb_rules = "",

        follow_mouse = 1,

        sensitivity = 0.8,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5,
})

----------------------------------------------------
-- KEYBINDINGS
----------------------------------------------------
require("keybindings")

----------------------------------------------------
-- WINDOWS AND WORKSPACES
----------------------------------------------------
require("windowrules")

----------------------------------------------------
-- Extra startup env vars (kept separate, same as the old config)
----------------------------------------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.device({
    name = "synps/2-synaptics-touchpad",
    enabled = false
    })
