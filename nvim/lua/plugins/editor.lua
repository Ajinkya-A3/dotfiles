-- lua/plugins/editor.lua
-- Small quality-of-life plugins grouped together.
return {
  {
    "nvim-tree/nvim-tree.lua",
    cmd = "NvimTreeToggle",
    keys = { { "<leader>n", "<cmd>NvimTreeToggle<CR>", desc = "File explorer" } },
    opts = {
      sync_root_with_cwd = true, -- tree root follows :cd / session switches
      respect_buf_cwd = true, -- use the buffer's folder when opening the tree
    },
  },

  { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {} },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
