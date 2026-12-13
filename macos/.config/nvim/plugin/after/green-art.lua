-- Dashboard art in folio's "green" (#c9c4b8), like Omarchy's green-art.lua
local function apply()
	vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = "#c9c4b8" })
end

apply()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("GreenArt", { clear = true }),
	callback = function()
		vim.schedule(apply)
	end,
})
