-- lua/config/options.lua
-- Core editor settings. No plugins involved.

-- Leader must be set BEFORE lazy.nvim loads, or plugin keymaps use the wrong key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true      -- case-sensitive only if you type a capital letter

-- Appearance
opt.termguicolors = true
opt.signcolumn = "yes"    -- always show, so text doesn't shift when signs appear
opt.wrap = false
opt.scrolloff = 8
opt.cursorline = true

-- Behaviour
opt.mouse = "a"
opt.clipboard = "unnamedplus"  -- share clipboard with the OS
opt.splitright = true
opt.splitbelow = true
opt.updatetime = 250
opt.undofile = true            -- undo history survives closing the file
opt.swapfile = false
opt.autoread = true            -- reload files changed outside Neovim (used by autosave's checktime)