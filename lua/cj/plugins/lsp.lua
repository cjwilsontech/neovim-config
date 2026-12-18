return {
	-- Non-lazy so Mason's bin dir is on PATH before formatters/servers are resolved.
	{
		"mason-org/mason.nvim",
		lazy = false,
		opts = {},
	},

	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"saghen/blink.cmp",
			{ "j-hui/fidget.nvim", opts = {} },
		},
		config = function()
			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						workspace = {
							checkThirdParty = false,
							-- Nvim runtime + luv types; lazy.nvim for plugin spec annotations.
							library = {
								vim.env.VIMRUNTIME,
								"${3rd}/luv/library",
								vim.fn.stdpath("data") .. "/lazy/lazy.nvim",
							},
						},
						diagnostics = {
							globals = { "it", "describe", "before_each", "after_each" },
						},
					},
				},
			})

			vim.lsp.config("zls", {
				root_markers = { "build.zig", "zls.json", ".git" },
				settings = {
					zls = {
						enable_inlay_hints = true,
						enable_snippets = true,
						warn_style = true,
					},
				},
			})
			vim.g.zig_fmt_parse_errors = 0
			vim.g.zig_fmt_autosave = 0

			-- automatic_enable calls vim.lsp.enable() for every Mason-installed server.
			-- stylua ships an LSP mode, but conform already runs it as a formatter.
			require("mason-lspconfig").setup({
				automatic_enable = { exclude = { "stylua" } },
				ensure_installed = {
					"astro",
					"clangd",
					"cmake",
					"cssls",
					"eslint",
					"gopls",
					"html",
					"lua_ls",
					"markdown_oxide",
					"pylsp",
					"rust_analyzer",
					"tailwindcss",
					"vtsls",
				},
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("cj-lsp-attach", { clear = true }),
				callback = function(args)
					local map = function(lhs, rhs, desc)
						vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = "LSP: " .. desc })
					end

					map("gD", vim.lsp.buf.declaration, "declaration")
					map("gd", vim.lsp.buf.definition, "definition")
					map("K", vim.lsp.buf.hover, "hover")
					map("gr", vim.lsp.buf.references, "references")
					map("gs", vim.lsp.buf.signature_help, "signature help")
					map("gi", vim.lsp.buf.implementation, "implementation")
					map("gt", vim.lsp.buf.type_definition, "type definition")
					map("<leader>gw", vim.lsp.buf.document_symbol, "document symbols")
					map("<leader>gW", vim.lsp.buf.workspace_symbol, "workspace symbols")
					map("<leader>ah", vim.lsp.buf.hover, "hover")
					map("<leader>af", vim.lsp.buf.code_action, "code action")
					map("<leader>ar", vim.lsp.buf.rename, "rename")
					map("<leader>ai", vim.lsp.buf.incoming_calls, "incoming calls")
					map("<leader>ao", vim.lsp.buf.outgoing_calls, "outgoing calls")
					map("<leader>ee", vim.diagnostic.open_float, "line diagnostics")
				end,
			})

			vim.diagnostic.config({
				virtual_text = true,
				severity_sort = true,
				float = {
					focusable = false,
					style = "minimal",
					border = "rounded",
					source = true,
					header = "",
					prefix = "",
				},
			})
		end,
	},
}
