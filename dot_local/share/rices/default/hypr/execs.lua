-- ######## Default rice session startup.
-- Shared session concerns (keyring, D-Bus env sync, cursor) come from base;
-- nothing rice-specific to add here — start.sh owns waybar/swaync/hyprpaper.
require("../../.local/share/rices/base/hypr/execs-core")
