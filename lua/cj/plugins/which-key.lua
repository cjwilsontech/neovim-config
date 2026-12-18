return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "modern",
		spec = {
			{ "<leader>c", group = "code" },
			{ "<leader>d", group = "debug" },
			{ "<leader>f", group = "find" },
			{ "<leader>g", group = "git" },
			{ "<leader>q", group = "session" },
			{ "<leader>r", group = "run tests" },
			{ "<leader>t", group = "toggle" },
			{ "gr", group = "lsp" },
			{ "[", group = "prev" },
			{ "]", group = "next" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer keymaps",
		},
	},
}
