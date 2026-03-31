require "nvchad.options"

local o = vim.o
local opt = vim.opt

-- UI
o.cursorline = true
o.cursorlineopt = "both"
o.relativenumber = true
o.scrolloff = 8
o.sidescrolloff = 8
o.signcolumn = "yes"
o.termguicolors = true
o.pumheight = 15

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.wrap = false
o.linebreak = true

-- Search
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true

-- Performance
o.updatetime = 250
o.timeoutlen = 400
o.undofile = true

-- Splits
o.splitbelow = true
o.splitright = true

-- Clipboard
opt.clipboard = "unnamedplus"

-- Fill chars for a cleaner look
opt.fillchars = {
  eob = " ",
  vert = "│",
}
