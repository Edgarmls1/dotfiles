---------------------
--- LOOK AND FEEL ---
---------------------

hl.config({
	general = {
		gaps_in  = 5,
		gaps_out = 15,

		border_size = 2,

		col = {
			active_border   = "rgba(bfb4baff)",
			inactive_border = "rgba(595959aa)",
		},

		resize_on_border = false,

		allow_tearing = false,

		layout = "dwindle",
	},

	decoration = {
		rounding = 0,

		active_opacity   = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled      = false,
			range        = 4,
			render_power = 3,
			color        = 0x1a1a1aee,
		},

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 2,
            vibrancy          = 0.1696,
            ignore_opacity    = true,
            new_optimizations = true,
            xray              = true,
        },
	},

	animations = {
		enabled = false,
	},

	dwindle = {
		preserve_split = true,
	    force_split    = 2,
	},

	master = {
		new_status = "master",
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo   = true,
	},
})

hl.curve( "bezier", { type = "bezier", points = { {0.5, 0.9}, {0.1, 1.1} } } )
hl.animation({ leaf = "windows",      enabled = true, speed = 5, bezier = "bezier", style = "popin" })
hl.animation({ leaf = "workspaces",   enabled = true, speed = 5, bezier = "bezier", style = "slidefade" })

-------------
--- INPUT ---
-------------

hl.config({
	input = {
		kb_layout  = "br",
		kb_variant = "abnt2",
		kb_model   = "",
		kb_options = "",
		kb_rules   = "",

		follow_mouse = 1,

		sensitivity = 0,

		touchpad = {
			natural_scroll = true,
		},
	},

    cursor = {
        no_hardware_cursors = true,
    },
})

hl.device({
	name        = "epic-mouse-v1",
	sensitivity = 0.5,
})
