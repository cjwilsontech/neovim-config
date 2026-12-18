local function neotest(fn)
	return function()
		fn(require("neotest"))
	end
end

return {
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		opts_extend = { "ensure_installed" },
		opts = { ensure_installed = { "gotestsum" } },
	},

	{
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-neotest/nvim-nio",
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
			{ "fredrikaverpil/neotest-golang", version = "*" },
			"nvim-neotest/neotest-python",
			"marilari88/neotest-vitest",
			"nvim-neotest/neotest-jest",
		},
		keys = {
			{ "<leader>rn", neotest(function(n)
				n.run.run()
			end), desc = "Run nearest" },
			{ "<leader>rf", neotest(function(n)
				n.run.run(vim.fn.expand("%"))
			end), desc = "Run file" },
			{ "<leader>ra", neotest(function(n)
				n.run.run(vim.uv.cwd())
			end), desc = "Run all" },
			{ "<leader>rl", neotest(function(n)
				n.run.run_last()
			end), desc = "Run last" },
			{ "<leader>rd", neotest(function(n)
				n.run.run({ strategy = "dap" })
			end), desc = "Debug nearest" },
			{ "<leader>rx", neotest(function(n)
				n.run.stop()
			end), desc = "Stop" },
			{ "<leader>rs", neotest(function(n)
				n.summary.toggle()
			end), desc = "Summary" },
			{
				"<leader>ro",
				neotest(function(n)
					n.output.open({ enter = true, auto_close = true })
				end),
				desc = "Output",
			},
			{ "<leader>rp", neotest(function(n)
				n.output_panel.toggle()
			end), desc = "Output panel" },
			{ "<leader>rw", neotest(function(n)
				n.watch.toggle(vim.fn.expand("%"))
			end), desc = "Watch file" },
		},
		config = function()
			require("neotest").setup({
				adapters = {
					require("neotest-golang")({ runner = "gotestsum" }),
					require("neotest-python"),
					require("neotest-vitest"),
					require("neotest-jest"),
					require("rustaceanvim.neotest"),
				},
			})
		end,
	},
}
