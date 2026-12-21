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

      -- nvim-tree supports only ONE tree window. Splitting it (Ctrl-w v / s) makes
      -- a copy whose Enter acts on the original window's cursor (often the ".."
      -- line, so you land in the parent folder). So the split keys do nothing in
      -- the tree pane: split from a file window, then pick files with barbar.
      on_attach = function(bufnr)
        local api = require("nvim-tree.api")
        api.config.mappings.default_on_attach(bufnr) -- keep all default keys
        local function blocked()
          vim.notify("Split from a file window, not the tree", vim.log.levels.INFO)
        end
        for _, lhs in ipairs({ "<C-w>v", "<C-w><C-v>", "<C-w>s", "<C-w><C-s>", "<C-w>n", "<C-w><C-n>" }) do
          vim.keymap.set("n", lhs, blocked, { buffer = bufnr, nowait = true, desc = "nvim-tree: no splits here" })
        end

        -- nvim-tree bug: W (collapse all) also marks the hidden root as closed, and
        -- from then on refresh (R), I/H filter toggles and the file watcher stop
        -- re-reading any folder you expand, so new or unhidden files never appear.
        -- Collapse, then mark the root open again.
        vim.keymap.set("n", "W", function()
          api.tree.collapse_all()
          local explorer = require("nvim-tree.core").get_explorer()
          if explorer then explorer.open = true end
        end, { buffer = bufnr, nowait = true, desc = "nvim-tree: Collapse All" })
      end,

      actions = {
        open_file = {
          -- with splits open, Enter/o opens the file in the split you were last in,
          -- instead of showing A/B/C letters and waiting for you to pick a window
          window_picker = { enable = false },
        },
      },
    },
  },

  { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {} },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
