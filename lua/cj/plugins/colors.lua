function ColorMyPencils(color)
	vim.o.background = "dark"
	vim.cmd.colorscheme(color or "gruvbox")
end

return {
	{
		"ellisonleao/gruvbox.nvim",
		name = "gruvbox",
		lazy = false,
		priority = 1000,
		opts = {
			italic = {
				strings = true,
				emphasis = true,
				comments = true,
				operators = false,
				folds = true,
			},
		},
		config = function(_, opts)
			require("gruvbox").setup(opts)
			ColorMyPencils()
		end,
	},

	-- Alternates: lazy.nvim loads these on `:colorscheme <name>` / ColorMyPencils("<name>").
	{
		"folke/tokyonight.nvim",
		lazy = true,
		opts = {
			style = "storm",
			transparent = true,
			styles = {
				comments = { italic = false },
				keywords = { italic = false },
				sidebars = "dark",
				floats = "dark",
			},
		},
	},
	{ "erikbackman/brightburn.vim", lazy = true },
}
