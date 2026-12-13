-- folio, the way Omarchy 4 builds it: aether with folio's colors.toml
-- (.config/omarchy/themes/folio/colors.toml in the Omarchy half of the repo).
-- magenta is aether's purple.
return {
	{
		"omacom/aether.nvim",
		branch = "v3",
		name = "aether",
		lazy = false,
		priority = 1000,
		opts = {
			transparent = true,
			styles = { sidebars = "transparent", floats = "transparent" },
			colors = {
				bg = "#0d0d0e",
				dark_bg = "#0a0a0b",
				darker_bg = "#070708",
				lighter_bg = "#1c1b1a",
				fg = "#e6e1d5",
				dark_fg = "#5f5c55",
				light_fg = "#c9c4b8",
				bright_fg = "#ffffff",
				muted = "#8b877d",
				accent = "#e6e1d5",
				selection = "#343330",
				red = "#ff4a2b",
				yellow = "#d9d4c7",
				orange = "#ff7a62",
				green = "#c9c4b8",
				cyan = "#bdb8ac",
				blue = "#a39f95",
				purple = "#b7b2a6",
				brown = "#343330",
				bright_red = "#ff7a62",
				bright_yellow = "#f1ede3",
				bright_green = "#e6e1d5",
				bright_cyan = "#e6e1d5",
				bright_blue = "#c9c4b8",
				bright_purple = "#d9d4c7",
			},
		},
		config = function(_, opts)
			require("aether").setup(opts)
		end,
	},
	{ "LazyVim/LazyVim", opts = { colorscheme = "aether" } },
}
