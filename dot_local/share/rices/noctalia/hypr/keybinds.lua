-- ######## Noctalia rice keybinds (Noctalia shell IPC).
-- Core binds (window/workspace/session) come from base; only shell-specific
-- binds live here.
require("../../.local/share/rices/base/hypr/binds-core")

-- ##! Shell (Noctalia IPC)
local ipc = "noctalia msg "

hl.bind("SUPER + R", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"), { description = "Noctalia launcher" })
hl.bind("ALT + TAB", hl.dsp.exec_cmd(ipc .. "window-switcher"), { description = "Window switcher" })
hl.bind("SUPER + N", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"), { description = "Control center" })
hl.bind("SUPER + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"), { description = "Clipboard history" })
hl.bind("SUPER + COMMA", hl.dsp.exec_cmd(ipc .. "settings-toggle"), { description = "Noctalia settings" })
hl.bind("SUPER + J", hl.dsp.exec_cmd(ipc .. "bar-toggle"), { description = "Toggle bar" })
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(ipc .. "notification-dnd-toggle"), { locked = true, description = "Toggle DND" })

-- Volume / brightness via Noctalia (gets you the OSD)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"), { locked = true })
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd(ipc .. "volume-mute"), { locked = true, description = "Toggle mute" })
-- Mic mute stays on wpctl (verify a Noctalia mic command exists with: noctalia msg --help)
hl.bind("ALT + XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true, description = "Toggle mic" })

-- ##! Utilities
hl.bind("Print", hl.dsp.exec_cmd(ipc .. "screenshot-fullscreen"), { locked = true })
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd(ipc .. "screenshot-region"), { non_consuming = true })
-- Dropped from default rice (rofi-dependent): cliphist picker (→ SUPER+V), emoji picker

-- ##! Session
-- Lock and shutdown binds are in base; suspend goes through Noctalia so
-- the shell's own lockscreen covers the suspend path.
hl.bind("SUPER + L", hl.dsp.exec_cmd("loginctl lock-session"), { description = "Lock" })
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd(ipc .. "session lock-and-suspend"), { locked = true, description = "Lock & suspend" })

-- ##! Media (Noctalia MPRIS IPC)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(ipc .. "media next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(ipc .. "media previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true })
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(ipc .. "media toggle"), { locked = true })
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd(ipc .. "media previous"), { locked = true })
