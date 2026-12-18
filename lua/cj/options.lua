-- Must be set before lazy.nvim loads so plugin keymaps resolve <leader> correctly.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- No remote plugins are used; disabling providers skips their startup probes.
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
	vim.g["loaded_" .. provider .. "_provider"] = 0
end

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.wrap = false
opt.termguicolors = true
opt.showmode = false -- mode is shown in the statusline

opt.tabstop = 3
opt.softtabstop = 3
opt.shiftwidth = 3
opt.expandtab = true
opt.smartindent = true

opt.swapfile = false
opt.backup = false
opt.undofile = true

opt.hlsearch = false
opt.incsearch = true
opt.ignorecase = true
opt.smartcase = true

opt.splitright = true
opt.splitbelow = true
opt.updatetime = 250
opt.isfname:append("@-@")

-- Treesitter folds; foldexpr returns 0 where no parser is attached. Start fully open.
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""
opt.foldlevel = 99
opt.foldlevelstart = 99
