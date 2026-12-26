-- lua/plugins/barbar.lua
return {
  "romgrk/barbar.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons", "lewis6991/gitsigns.nvim" },
  init = function() vim.g.barbar_auto_setup = false end,
  event = "BufAdd",
  opts = {},
  keys = {
    { "<S-h>",      "<cmd>BufferPrevious<CR>",            desc = "Previous buffer" },
    { "<S-l>",      "<cmd>BufferNext<CR>",                desc = "Next buffer" },
    { "<leader>bc", "<cmd>BufferClose<CR>",               desc = "Close buffer" },
    { "<leader>bp", "<cmd>BufferPick<CR>",                desc = "Pick buffer" },
    { "<leader>bo", "<cmd>BufferCloseAllButCurrent<CR>",  desc = "Close others" },
  },
}}
