local prettier_filetypes = {
	"astro",
	"css",
	"gotmpl",
	"graphql",
	"handlebars",
	"html",
	"javascript",
	"javascriptreact",
	"json",
	"jsonc",
	"less",
	"markdown",
	"markdown.mdx",
	"scss",
	"typescript",
	"typescriptreact",
	"vue",
	"yaml",
}

local formatters_by_ft = {
	c = { "clang-format" },
	cpp = { "clang-format" },
	go = { "gofmt" },
	lua = { "stylua" },
	sh = { "shfmt" },
	bash = { "shfmt" },
	zsh = { "shfmt" },
}
for _, ft in ipairs(prettier_filetypes) do
	formatters_by_ft[ft] = { "prettierd" }
end

local function format()
	require("conform").format({ async = true, lsp_format = "fallback" })
end

return {
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		cmd = "ConformInfo",
		keys = {
			{ "<leader>f", format, mode = { "n", "v" }, desc = "Format buffer/selection" },
			{ "<leader>=", format, mode = { "n", "v" }, desc = "Format buffer/selection" },
		},
		opts = {
			formatters_by_ft = formatters_by_ft,
			format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
		},
	},

	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason-org/mason.nvim" },
		event = "VeryLazy",
		opts = {
			ensure_installed = { "prettierd", "clang-format", "shfmt", "stylua" },
		},
	},
}
