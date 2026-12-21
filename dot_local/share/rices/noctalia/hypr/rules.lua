-- ######## Noctalia rice rules (Noctalia shell surfaces).
-- Core window/workspace/rofi rules come from base; only shell-specific
-- rules live here.
require("../../.local/share/rices/base/hypr/rules-core")

-- Noctalia settings window
hl.window_rule({
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = { 1080, 920 },
})

-- Blur for Noctalia surfaces; no_anim lets Noctalia's own animations run
hl.layer_rule({
    name = "noctalia",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})
