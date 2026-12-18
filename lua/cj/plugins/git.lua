return {
	{
		"tpope/vim-fugitive",
		cmd = { "Git", "G", "Gvdiffsplit" },
		keys = {
			{ "<leader>gs", "<cmd>Git<cr>", desc = "Status (fugitive)" },
			{ "<leader>gB", "<cmd>Git blame<cr>", desc = "Blame buffer" },
		},
	},

	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			on_attach = function(buf)
				local gs = require("gitsigns")
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
				end
				local function selection()
					return { vim.fn.line("."), vim.fn.line("v") }
				end

				map("n", "]h", function()
					gs.nav_hunk("next")
				end, "Next hunk")
				map("n", "[h", function()
					gs.nav_hunk("prev")
				end, "Prev hunk")
				map("n", "<leader>ga", gs.stage_hunk, "Stage hunk")
				map("x", "<leader>ga", function()
					gs.stage_hunk(selection())
				end, "Stage selection")
				map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
				map("x", "<leader>gr", function()
					gs.reset_hunk(selection())
				end, "Reset selection")
				map("n", "<leader>gp", gs.preview_hunk_inline, "Preview hunk")
				map("n", "<leader>gb", function()
					gs.blame_line({ full = true })
				end, "Blame line")
				map("n", "<leader>gd", gs.diffthis, "Diff against index")
				map({ "o", "x" }, "ih", gs.select_hunk, "Inside hunk")
			end,
		},
	},
}
