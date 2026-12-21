-- ######## Default rice rules (Waybar, SwayNC, Wlogout).
-- Core window/workspace/rofi rules come from base; only shell-specific
-- layer rules live here.
require("../../.local/share/rices/base/hypr/rules-core")

-- ######## Layer rules
-- Waybar
hl.layer_rule({
    match = {
        namespace = "waybar",
    },
    blur = true,
    ignore_alpha = 0.2,
})
-- Wlogout
hl.layer_rule({
    match = {
        namespace = "logout_dialog",
    },
    blur = true,
    ignore_alpha = 0.2,
})
-- SwayNC Control Center
hl.layer_rule({
    match = {
        namespace = "swaync-control-center",
    },
    animation = "slide right",
    blur = true,
    ignore_alpha = 0.2,
})
-- SwayNC Notifications
hl.layer_rule({
    match = {
        namespace = "swaync-notification-window",
    },
    animation = "slide right",
    blur = true,
    ignore_alpha = 0.2,
})
