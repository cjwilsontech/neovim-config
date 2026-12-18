return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	lazy = false, -- neo-tree lazy-loads itself; needed for netrw hijacking
	keys = {
		{ "<leader>n", "<cmd>Neotree toggle<cr>", desc = "Toggle Neo-tree" },
	},
	---@module "neo-tree"
	---@type neotree.Config?
	opts = {},
}
