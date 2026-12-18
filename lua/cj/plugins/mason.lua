return {
	-- Non-lazy so Mason's bin dir is on PATH before formatters/servers/adapters are resolved.
	{
		"mason-org/mason.nvim",
		lazy = false,
		opts = {},
	},

	-- Feature modules contribute tools via their own fragment. Every fragment declares opts_extend
	-- because lazy.nvim merges in import order and only extends once it has seen the declaration.
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason-org/mason.nvim", "mason-org/mason-lspconfig.nvim" },
		event = "VeryLazy",
		opts_extend = { "ensure_installed" },
		opts = { ensure_installed = {} },
	},
}
