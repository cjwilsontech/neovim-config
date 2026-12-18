local function pick(source, opts)
	return function()
		Snacks.picker[source](opts)
	end
end

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	dependencies = { "nvim-tree/nvim-web-devicons" },
	---@type snacks.Config
	opts = {
		picker = { enabled = true },
		-- Explorer renames notify LSP servers so imports are updated.
		explorer = { enabled = true, replace_netrw = true },
	},
	keys = {
		{
			"<leader>e",
			function()
				Snacks.explorer()
			end,
			desc = "Explorer",
		},

		{ "<leader>ff", pick("files"), desc = "Files" },
		{ "<C-p>", pick("git_files"), desc = "Git files" },
		{ "<leader>fg", pick("grep"), desc = "Grep" },
		{ "<leader>fw", pick("grep_word"), mode = { "n", "x" }, desc = "Grep word/selection" },
		{ "<leader>fb", pick("buffers"), desc = "Buffers" },
		{ "<leader>fr", pick("recent"), desc = "Recent files" },
		{ "<leader>fh", pick("help"), desc = "Help pages" },
		{ "<leader>fk", pick("keymaps"), desc = "Keymaps" },
		{ "<leader>fd", pick("diagnostics"), desc = "Diagnostics" },
		{ "<leader>fs", pick("lsp_symbols"), desc = "Symbols (buffer)" },
		{ "<leader>fS", pick("lsp_workspace_symbols"), desc = "Symbols (workspace)" },
		{ "<leader>fc", pick("files", { cwd = vim.fn.stdpath("config") }), desc = "Config files" },
		{ "<leader>fR", pick("resume"), desc = "Resume last picker" },

		{ "<leader>gl", pick("git_log"), desc = "Git log" },
	},
	init = function()
		vim.api.nvim_create_autocmd("User", {
			pattern = "VeryLazy",
			callback = function()
				Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>tw")
				Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>ts")
				Snacks.toggle.diagnostics():map("<leader>td")
				Snacks.toggle.inlay_hints():map("<leader>th")
			end,
		})
	end,
}
