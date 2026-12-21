-- ######## Noctalia rice session startup.
-- Shared session concerns (keyring, D-Bus env sync, cursor) come from base.
-- The shell replaces waybar/swaync/rofi/hyprpaper; Noctalia's own clipboard
-- panel replaces the cliphist watchers.
require("../../.local/share/rices/base/hypr/execs-core")

-- Boot lock: wait for the shell's IPC, then lock. If Noctalia never
-- comes up (15s), fall back to hyprlock so the session is never left
-- unlocked on an autologin, remote-access machine.
hl.on("hyprland.start", function()
    hl.exec_cmd([[sh -c 'i=0; while [ $i -lt 30 ]; do noctalia msg status >/dev/null 2>&1 && exec noctalia msg session lock; i=$((i+1)); sleep 0.5; done; exec hyprlock']])
end)
