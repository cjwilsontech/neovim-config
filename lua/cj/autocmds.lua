vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
	group = vim.api.nvim_create_augroup("cj-hl-op", { clear = true }),
	desc = "Briefly highlight yanked and pasted text",
	callback = function()
		vim.hl.hl_op()
	end,
})
