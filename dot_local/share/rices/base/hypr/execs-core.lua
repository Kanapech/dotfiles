-- ######## Core session startup shared by every rice.
-- Rice-specific shell startup lives in each rice's execs.lua (and its
-- start.sh); only shell-agnostic session concerns belong here.

hl.on("hyprland.start", function()
    -- Core components (authentication, plugins, D-Bus env sync)
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hyprpm reload -n")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS")

    -- Cursor
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
