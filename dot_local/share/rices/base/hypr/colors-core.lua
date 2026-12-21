-- ######## Core colors shared by every rice.
-- Compositor-side colors; the shell palette belongs to each rice's shell
-- (Noctalia: `noctalia msg color-scheme-set builtin Noctalia`).

hl.config({
    general = {
        col = {
            active_border = "rgba(91919177)",
            inactive_border = "rgba(47474755)",
        },
    },
    misc = {
        background_color = "rgba(131313FF)",
    },
})

-- Pinned windows get an accent border
hl.window_rule({
    match = { pin = true },
    border_color = "rgba(ffb960AA) rgba(ffb96077)",
})
