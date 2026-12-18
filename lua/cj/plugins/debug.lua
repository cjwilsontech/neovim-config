local function dap(fn, ...)
	local args = { ... }
	return function()
		require("dap")[fn](unpack(args))
	end
end

local js_filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact" }

local function setup_js(d)
	d.adapters["pwa-node"] = {
		type = "server",
		host = "localhost",
		port = "${port}",
		executable = { command = "js-debug-adapter", args = { "${port}" } },
	}
	for _, ft in ipairs(js_filetypes) do
		d.configurations[ft] = {
			{
				type = "pwa-node",
				request = "launch",
				name = "Launch current file",
				program = "${file}",
				cwd = "${workspaceFolder}",
			},
			{
				type = "pwa-node",
				request = "attach",
				name = "Attach to process",
				processId = require("dap.utils").pick_process,
				cwd = "${workspaceFolder}",
			},
		}
	end
end

return {
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		opts_extend = { "ensure_installed" },
		opts = {
			ensure_installed = { "codelldb", "debugpy", "delve", "js-debug-adapter" },
		},
	},

	{
		"mfussenegger/nvim-dap",
		dependencies = {
			{ "igorlfs/nvim-dap-view", version = "1.*", opts = { auto_toggle = true } },
			"jay-babu/mason-nvim-dap.nvim",
			{ "leoluz/nvim-dap-go", opts = {} },
		},
		keys = {
			{ "<leader>db", dap("toggle_breakpoint"), desc = "Toggle breakpoint" },
			{
				"<leader>dB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Condition: "))
				end,
				desc = "Conditional breakpoint",
			},
			{ "<leader>dc", dap("continue"), desc = "Start/continue" },
			{ "<leader>dn", dap("step_over"), desc = "Step over (next)" },
			{ "<leader>di", dap("step_into"), desc = "Step into" },
			{ "<leader>do", dap("step_out"), desc = "Step out" },
			{ "<leader>dr", dap("run_to_cursor"), desc = "Run to cursor" },
			{ "<leader>dl", dap("run_last"), desc = "Run last" },
			{ "<leader>dt", dap("terminate"), desc = "Terminate" },
			{ "<leader>dv", "<cmd>DapViewToggle<cr>", desc = "Toggle debug view" },
			{ "<leader>dw", "<cmd>DapViewWatch<cr>", mode = { "n", "x" }, desc = "Watch expression" },
		},
		config = function()
			local d = require("dap")

			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

			-- Python and C/C++/Rust (codelldb) use mason-nvim-dap's defaults.
			-- Go is configured by nvim-dap-go; JS/TS has no default, so it is set up here.
			require("mason-nvim-dap").setup({
				handlers = {
					function(config)
						require("mason-nvim-dap").default_setup(config)
					end,
					delve = function() end,
				},
			})
			setup_js(d)
		end,
	},
}
