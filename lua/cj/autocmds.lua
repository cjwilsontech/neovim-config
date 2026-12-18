vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("cj-yank-highlight", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})
