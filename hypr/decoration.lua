local c = require("colors")

hl.config({
    general = {
        gaps_in     = 2,
        gaps_out    = 4,
        border_size = 1,

        col = {
            active_border   = { colors = { c.rgba("teal", "ee"), c.rgba("orange", "ee") }, angle = 45 },
            inactive_border = c.rgba("surface2", "aa"),
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 0,
        rounding_power = 2,

        active_opacity   = 0.92,
        inactive_opacity = 0.82,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled    = true,
            size       = 8,
            passes     = 3,
            noise      = 0.02,
            contrast   = 0.9,
            brightness = 0.85,
            vibrancy   = 0.2,
            popups     = true,
            xray       = false,
        },
    },
})

for _, ns in ipairs({ "waybar", "notifications", "anyrun" }) do
    hl.layer_rule({
        name         = "blur-" .. ns,
        match        = { namespace = ns },
        blur         = true,
        ignore_alpha = 0.2,
    })
end

hl.window_rule({
    name    = "solid-apps",
    match   = { class = "^(kitty|librewolf)$" },
    opacity = "1.0 override 1.0 override",
})
