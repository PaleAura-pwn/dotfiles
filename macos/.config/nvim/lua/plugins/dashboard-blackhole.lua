-- Start screen: milli.nvim's animated black hole (https://github.com/amansingh-afk/milli.nvim)
-- in place of the planet (that version is kept as dashboard-planet.lua.off).
-- Keeps its own white/black/red colours, which suit folio's red accent.
return {
	{ "amansingh-afk/milli.nvim", lazy = false },
	{
		"folke/snacks.nvim",
		dependencies = { "amansingh-afk/milli.nvim" },
		opts = function(_, opts)
			local ok, milli = pcall(require, "milli")
			if not ok then
				return
			end
			local splash = milli.load({ splash = "blackhole" })
			opts.dashboard = opts.dashboard or {}
			opts.dashboard.width = math.max(60, splash.cols or 60)
			opts.dashboard.preset = opts.dashboard.preset or {}
			-- frame 1 seeds the header; milli finds it in the buffer and animates over it
			opts.dashboard.preset.header = table.concat(splash.frames[1], "\n")
		end,
		config = function(_, opts)
			require("snacks").setup(opts)
			pcall(function()
				require("milli").snacks({ splash = "blackhole", loop = true })
			end)
		end,
	},
}
