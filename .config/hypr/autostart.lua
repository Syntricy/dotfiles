----------------------------------------------------
-- AUTOSTART
-- https://wiki.hypr.land/Configuring/Basics/Autostart/
----------------------------------------------------

-- Runs once, at real Hyprland startup (equivalent to old "exec-once")
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("awww-daemon && awww restore")
    hl.exec_cmd("emacs --daemon")
    hl.exec_cmd("hyprctl setcursor Skyrim-by-ru5tyshark-cursors 24")
end)

-- Runs every time the config (re)loads (equivalent to old plain "exec")
hl.exec_cmd('gsettings set org.gnome.desktop.interface gtk-theme "YOUR_DARK_GTK3_THEME"')
hl.exec_cmd('gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"')
