-- obsidian.nvim: the Obsidian vault from Neovim (tmux window 3, the notes desk).
-- Wikilinks, backlinks, search, new and daily notes; the files stay plain Markdown,
-- so the Obsidian app sees every change.
return {
	{
		"obsidian-nvim/obsidian.nvim",
		version = "*",
		ft = "markdown",
		cmd = "Obsidian",
		opts = {
			legacy_commands = false,
			workspaces = {
				{ name = "vault", path = "~/Documents/Obsidian Vault" },
			},
			picker = { name = "snacks.pick" },
			completion = { blink = true, nvim_cmp = false, min_chars = 2 },
			daily_notes = { folder = "Daily" },
			attachments = { img_folder = "." },
			ui = { enable = false }, -- LazyVim's markdown rendering stays in charge
		},
		keys = {
			{ "<leader>on", "<cmd>Obsidian new<cr>", desc = "New note" },
			{ "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Open note" },
			{ "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search notes" },
			{ "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
			{ "<leader>ot", "<cmd>Obsidian today<cr>", desc = "Today's note" },
			{ "<leader>ol", "<cmd>Obsidian links<cr>", desc = "Links in this note" },
			{ "<leader>oT", "<cmd>Obsidian tags<cr>", desc = "Tags" },
		},
	},
	{ "folke/which-key.nvim", opts = { spec = { { "<leader>o", group = "obsidian" } } } },
}
