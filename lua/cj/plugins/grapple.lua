local keys = {
	{ "<leader>m", "<cmd>Grapple toggle<cr>", desc = "Mark file" },
	{ "<leader>M", "<cmd>Grapple toggle_tags<cr>", desc = "Marked files menu" },
}
for i = 1, 5 do
	table.insert(keys, { "<leader>" .. i, "<cmd>Grapple select index=" .. i .. "<cr>", desc = "Marked file " .. i })
end

return {
	"cbochs/grapple.nvim",
	cmd = "Grapple",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = keys,
	opts = {},
}
