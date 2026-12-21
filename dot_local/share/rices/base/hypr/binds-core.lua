-- ######## Core binds shared by every rice.
-- Rice-specific shells (bar/launcher/notifications/media) live in each
-- rice's own keybinds.lua, which requires this file first.

-- ##! Window

-- Focusing

hl.bind("SUPER + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind("SUPER + mouse:274",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind("SUPER + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)


-- Focus in direction

hl.bind("SUPER + Left",
    hl.dsp.focus({ direction = "left" })
)

hl.bind("SUPER + Right",
    hl.dsp.focus({ direction = "right" })
)

hl.bind("SUPER + Up",
    hl.dsp.focus({ direction = "up" })
)

hl.bind("SUPER + Down",
    hl.dsp.focus({ direction = "down" })
)

hl.bind("SUPER + BracketLeft",
    hl.dsp.focus({ direction = "left" })
)

hl.bind("SUPER + BracketRight",
    hl.dsp.focus({ direction = "right" })
)


-- Move in direction

hl.bind("SUPER + SHIFT + Left",
    hl.dsp.window.move({ direction = "left" })
)

hl.bind("SUPER + SHIFT + Right",
    hl.dsp.window.move({ direction = "right" })
)

hl.bind("SUPER + SHIFT + Up",
    hl.dsp.window.move({ direction = "up" })
)

hl.bind("SUPER + SHIFT + Down",
    hl.dsp.window.move({ direction = "down" })
)


-- Close

hl.bind("ALT + F4",
    hl.dsp.window.close()
)

hl.bind("SUPER + Q",
    hl.dsp.window.close()
)

hl.bind("SUPER + SHIFT + ALT + Q",
    hl.dsp.exec_cmd("hyprctl kill")
)


-- Window split ratio

hl.bind("SUPER + Semicolon",
    hl.dsp.layout("splitratio -0.1"),
    { repeating = true }
)

hl.bind("SUPER + Apostrophe",
    hl.dsp.layout("splitratio +0.1"),
    { repeating = true }
)


-- Positioning mode

hl.bind("SUPER + ALT + Space",
    hl.dsp.window.float({ action = "toggle" })
)

hl.bind("SUPER + D",
    hl.dsp.window.fullscreen({ mode = 1 })
)

hl.bind("SUPER + F",
    hl.dsp.window.fullscreen({ mode = 0 })
)

hl.bind("SUPER + ALT + F",
    hl.dsp.exec_cmd("hyprctl dispatch fullscreenstate 0 3")
)

hl.bind("SUPER + P",
    hl.dsp.window.pin()
)

-- Send to workspace left/right (scroll)

hl.bind("SUPER + SHIFT + mouse_down",
    hl.dsp.window.move({ workspace = "r+1" })
)

hl.bind("SUPER + SHIFT + mouse_up",
    hl.dsp.window.move({ workspace = "r-1" })
)

hl.bind("SUPER + ALT + mouse_down",
    hl.dsp.window.move({ workspace = "+1" })
)

hl.bind("SUPER + ALT + mouse_up",
    hl.dsp.window.move({ workspace = "-1" })
)


-- Send to workspace left/right (Page Up/Down)

hl.bind("SUPER + ALT + Page_Down",
    hl.dsp.window.move({ workspace = "+1" })
)

hl.bind("SUPER + ALT + Page_Up",
    hl.dsp.window.move({ workspace = "-1" })
)

hl.bind("SUPER + SHIFT + Page_Down",
    hl.dsp.window.move({ workspace = "r+1" })
)

hl.bind("SUPER + SHIFT + Page_Up",
    hl.dsp.window.move({ workspace = "r-1" })
)

hl.bind("CTRL + SUPER + SHIFT + Right",
    hl.dsp.window.move({ workspace = "r+1" })
)

hl.bind("CTRL + SUPER + SHIFT + Left",
    hl.dsp.window.move({ workspace = "r-1" })
)


-- Send to scratchpad

hl.bind("SUPER + ALT + S",
    hl.dsp.window.move({ workspace = "special" })
)

hl.bind("CTRL + SUPER + S",
    hl.dsp.workspace.toggle_special("special")
)


-- Focus left/right workspaces

hl.bind("CTRL + SUPER + Right",
    hl.dsp.focus({ workspace = "r+1" })
)

hl.bind("CTRL + SUPER + Left",
    hl.dsp.focus({ workspace = "r-1" })
)


-- Focus busy left/right

hl.bind("CTRL + SUPER + ALT + Right",
    hl.dsp.focus({ workspace = "m+1" })
)

hl.bind("CTRL + SUPER + ALT + Left",
    hl.dsp.focus({ workspace = "m-1" })
)


-- Focus left/right (Page Up/Down)

hl.bind("SUPER + Page_Down",
    hl.dsp.focus({ workspace = "+1" })
)

hl.bind("SUPER + Page_Up",
    hl.dsp.focus({ workspace = "-1" })
)

hl.bind("CTRL + SUPER + Page_Down",
    hl.dsp.focus({ workspace = "r+1" })
)

hl.bind("CTRL + SUPER + Page_Up",
    hl.dsp.focus({ workspace = "r-1" })
)


-- Focus left/right (scroll)

hl.bind("SUPER + mouse_up",
    hl.dsp.focus({ workspace = "-1" })
)

hl.bind("SUPER + mouse_down",
    hl.dsp.focus({ workspace = "+1" })
)

hl.bind("CTRL + SUPER + mouse_up",
    hl.dsp.focus({ workspace = "r+1" })
)

hl.bind("CTRL + SUPER + mouse_down",
    hl.dsp.focus({ workspace = "r-1" })
)


-- ##! Workspaces (number keys)

for i = 1, 10 do
    local key = i == 10 and "0" or tostring(i)

    hl.bind(
        "SUPER + " .. key,
        hl.dsp.focus({ workspace = i })
    )

    hl.bind(
        "SUPER + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i })
    )
end


-- ##! Special

hl.bind("SUPER + S",
    hl.dsp.workspace.toggle_special("special")
)

hl.bind("SUPER + mouse:275",
    hl.dsp.workspace.toggle_special("special")
)

hl.bind("CTRL + SUPER + BracketLeft",
    hl.dsp.focus({ workspace = "-1" })
)

hl.bind("CTRL + SUPER + BracketRight",
    hl.dsp.focus({ workspace = "+1" })
)

hl.bind("CTRL + SUPER + Up",
    hl.dsp.focus({ workspace = "r-5" })
)

hl.bind("CTRL + SUPER + Down",
    hl.dsp.focus({ workspace = "r+5" })
)


-- ##! Session
-- Suspend is rice-owned (shell-specific lock-and-suspend paths).

hl.bind(
    "SUPER + L",
    hl.dsp.exec_cmd("loginctl lock-session"),
    { description = "Lock" }
)

hl.bind(
    "CTRL + SHIFT + ALT + SUPER + Delete",
    hl.dsp.exec_cmd("systemctl poweroff || loginctl poweroff"),
    { description = "Shutdown" }
)
