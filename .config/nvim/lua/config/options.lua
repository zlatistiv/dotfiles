vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

-- disable netrw before any plugin loads (nvim-tree replaces it)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.schedule(function() vim.opt.clipboard = 'unnamedplus' end)
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 1000 -- time to finish a mapped key combo (e.g. <leader>xx)
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = false
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 999
vim.opt.winborder = "solid" -- https://neovim.io/doc/user/options.html#'winborder'
vim.opt.fileformats = { "unix", "dos" }

-- Default indentation: 8-wide hard tabs. These are only defaults:
-- vim-sleuth and filetype plugins can still override them per buffer.
vim.opt.tabstop = 8
vim.opt.shiftwidth = 0 -- always mirrors tabstop
vim.opt.expandtab = false
