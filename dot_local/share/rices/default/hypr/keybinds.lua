-- ######## Default rice keybinds (Waybar, SwayNC, Rofi, hyprpaper).
-- Core binds (window/workspace/session) come from base; only shell-specific
-- binds live here.
require("../../.local/share/rices/base/hypr/binds-core")

-- ##! Shell
hl.bind("SUPER + R", hl.dsp.exec_cmd("pkill rofi || rofi -show drun"))

hl.bind("XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl s 5%+"),
    { locked = true, repeating = true }
)

hl.bind("XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl s 5%-"),
    { locked = true, repeating = true }
)

hl.bind("XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"),
    { locked = true, repeating = true }
)

hl.bind("XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
    { locked = true, repeating = true }
)

hl.bind("XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"),
    { locked = true }
)

hl.bind("SUPER + SHIFT + M",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"),
    { locked = true, description = "Toggle mute" }
)

hl.bind("ALT + XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true }
)

hl.bind("XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true }
)

hl.bind("SUPER + ALT + M",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true, description = "Toggle mic" }
)


-- Bar

hl.bind("SUPER + J",
    hl.dsp.exec_cmd("pkill -SIGUSR1 waybar")
)

hl.bind("SUPER + SHIFT + J",
    hl.dsp.exec_cmd("pkill -SIGUSR2 waybar")
)


-- Notifications

hl.bind("SUPER + N",
    hl.dsp.exec_cmd("swaync-client -t")
)


-- ##! Utilities

hl.bind("SUPER + V",
    hl.dsp.exec_cmd("pkill rofi || cliphist list | rofi -dmenu | cliphist decode | wl-copy"),
    { description = "Copy clipboard history entry" }
)

hl.bind("Print",
    hl.dsp.exec_cmd("grim - | wl-copy"),
    { locked = true }
)

hl.bind("CTRL + Print",
    hl.dsp.exec_cmd([[mkdir -p $(xdg-user-dir PICTURES)/Screenshots && grim $(xdg-user-dir PICTURES)/Screenshots/Screenshot_"$(date '+%Y-%m-%d_%H.%M.%S')".png]]),
    { locked = true, non_consuming = true }
)

hl.bind("SUPER + SHIFT + S",
    hl.dsp.exec_cmd([[mkdir -p $(xdg-user-dir PICTURES)/Screenshots && FILE=$(xdg-user-dir PICTURES)/Screenshots/Screenshot_"$(date '+%Y-%m-%d_%H.%M.%S')" && grim -g "$(slurp)" $FILE && cat $FILE | wl-copy]]),
    { non_consuming = true }
)

hl.bind("SUPER + F1",
    hl.dsp.exec_cmd("~/.local/share/rices/default/hypr/scripts/gamemode.sh")
)


-- Emoji Picker

hl.bind("SUPER + period",
    hl.dsp.exec_cmd([[pkill rofi || BEMOJI_PICKER_CMD="rofi -dmenu" bemoji -t -c -n]])
)



-- ##! Session
-- Lock and shutdown binds are in base; suspend is shell-owned here because
-- the default rice locks via hyprlock and suspends directly.

hl.bind(
    "SUPER + SHIFT + L",
    hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"),
    { locked = true, description = "Suspend system" }
)


-- ##! Media

hl.bind(
    "SUPER + SHIFT + N",
    hl.dsp.exec_cmd([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]]),
    { locked = true }
)

hl.bind(
    "XF86AudioNext",
    hl.dsp.exec_cmd([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]]),
    { locked = true }
)

hl.bind(
    "XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true }
)

hl.bind(
    "SUPER + SHIFT + ALT + mouse:275",
    hl.dsp.exec_cmd("playerctl previous")
)

hl.bind(
    "SUPER + SHIFT + ALT + mouse:276",
    hl.dsp.exec_cmd([[playerctl next || playerctl position `bc <<< "100 * $(playerctl metadata mpris:length) / 1000000 / 100"`]])
)

hl.bind(
    "SUPER + SHIFT + B",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true }
)

hl.bind(
    "SUPER + SHIFT + P",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

hl.bind(
    "XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

hl.bind(
    "XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)



-- ##! Cursed stuff
-- Make window not amogus large

hl.bind(
    "CTRL + SUPER + Backslash",
    hl.dsp.exec_cmd("hyprctl dispatch resizeactive exact 640 480")
)
