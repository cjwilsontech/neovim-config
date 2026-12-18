local parsers = {
	"astro",
	"bash",
	"c",
	"cpp",
	"css",
	"diff",
	"dockerfile",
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
	"toml",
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

local textobjects = {
	{ key = "f", query = "function", name = "function" },
	{ key = "c", query = "class", name = "class" },
	{ key = "a", query = "parameter", name = "argument" },
	{ key = "l", query = "loop", name = "loop" },
}

local function textobject_keys()
	local keys = {}
	local function add(lhs, rhs, mode, desc)
		table.insert(keys, { lhs, rhs, mode = mode, desc = desc })
	end

	for _, obj in ipairs(textobjects) do
		for _, scope in ipairs({ "outer", "inner" }) do
			local prefix = scope == "outer" and "a" or "i"
			local capture = "@" .. obj.query .. "." .. scope
			add(prefix .. obj.key, function()
				require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
			end, { "x", "o" }, scope .. " " .. obj.name)
		end
	end

	-- Moves are limited to functions and classes; ]a/[a and ]l/[l are Nvim defaults (arglist/loclist).
	for _, obj in ipairs({ textobjects[1], textobjects[2] }) do
		local capture = "@" .. obj.query .. ".outer"
		local lower, upper = obj.key, obj.key:upper()
		local moves = {
			{ "]" .. lower, "goto_next_start", "Next " .. obj.name .. " start" },
			{ "[" .. lower, "goto_previous_start", "Prev " .. obj.name .. " start" },
			{ "]" .. upper, "goto_next_end", "Next " .. obj.name .. " end" },
			{ "[" .. upper, "goto_previous_end", "Prev " .. obj.name .. " end" },
		}
		for _, m in ipairs(moves) do
			local lhs, fn, desc = m[1], m[2], m[3]
			local shadows_diff_nav = lhs == "]c" or lhs == "[c"
			add(lhs, function()
				-- Keep native ]c/[c (next/prev change) in diff mode.
				if shadows_diff_nav and vim.wo.diff then
					return vim.cmd("normal! " .. lhs)
				end
				require("nvim-treesitter-textobjects.move")[fn](capture, "textobjects")
			end, { "n", "x", "o" }, desc)
		end
	end

	add("<leader>cs", function()
		require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
	end, "n", "Swap argument with next")
	add("<leader>cS", function()
		require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
	end, "n", "Swap argument with previous")

	return keys
end

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- main branch does not support lazy-loading
		build = ":TSUpdate",
		opts_extend = { "ensure_installed" },
		opts = { ensure_installed = parsers },
		config = function(_, opts)
			local ts = require("nvim-treesitter")
			ts.install(opts.ensure_installed)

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
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		event = { "BufReadPost", "BufNewFile" },
		init = function()
			-- Built-in ftplugin maps (e.g. ]m, ]] in python) would shadow these.
			vim.g.no_plugin_maps = true
		end,
		opts = {
			select = { lookahead = true },
			move = { set_jumps = true },
		},
		keys = textobject_keys(),
	},

	{
		"nvim-treesitter/nvim-treesitter-context",
		event = { "BufReadPost", "BufNewFile" },
		opts = { mode = "cursor", max_lines = 3 },
		keys = {
			{ "<leader>tc", "<cmd>TSContext toggle<cr>", desc = "Treesitter context" },
		},
	},
}
