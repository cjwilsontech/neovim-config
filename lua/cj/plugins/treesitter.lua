local parsers = {
	"astro",
	"bash",
	"c",
	"cpp",
	"css",
	"diff",
	"git_config",
	"git_rebase",
	"gitattributes",
	"gitcommit",
	"gitignore",
	"go",
	"graphql",
	"html",
	"java",
	"javascript",
	"json",
	"lua",
	"markdown",
	"markdown_inline",
	"python",
	"query",
	"regex",
	"rust",
	"scss",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"yaml",
}

local no_indent = { yaml = true, python = true, html = true }

local function attach(buf, lang)
	if not pcall(vim.treesitter.start, buf, lang) then
		return
	end
	if not no_indent[lang] then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- main branch does not support lazy-loading
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.install(parsers)

			local available = {}
			for _, lang in ipairs(ts.get_available()) do
				available[lang] = true
			end

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("cj-treesitter", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end
					if vim.treesitter.language.add(lang) then
						attach(args.buf, lang)
					elseif available[lang] then
						-- Auto-install unknown parsers, then attach once ready.
						ts.install(lang):await(function(err)
							if err then
								return
							end
							vim.schedule(function()
								if vim.api.nvim_buf_is_valid(args.buf) then
									attach(args.buf, lang)
								end
							end)
						end)
					end
				end,
			})
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter-context",
		event = { "BufReadPost", "BufNewFile" },
		opts = { mode = "cursor", max_lines = 3 },
		keys = {
			{ "<leader>tt", "<cmd>TSContext toggle<cr>", desc = "Toggle Treesitter Context" },
		},
	},
}
