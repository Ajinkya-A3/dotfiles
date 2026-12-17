-- lua/plugins/autosession.lua
-- Saves your open files/splits per project folder on quit, restores them on `nvim`
return {
  {
    "rmagatti/auto-session",
    lazy = false, -- must run at startup to restore
    keys = {
      { "<leader>ss", "<cmd>AutoSession search<CR>", desc = "Session: search / switch" },
      { "<leader>sw", "<cmd>AutoSession save<CR>", desc = "Session: save now" },
      { "<leader>sr", "<cmd>AutoSession restore<CR>", desc = "Session: restore" },
      { "<leader>sd", "<cmd>AutoSession delete<CR>", desc = "Session: delete this folder's" },
    },
    init = function()
      -- what a session remembers ("terminal" left out: toggleterm terminals don't restore properly)
      vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,localoptions"
    end,
    ---@module "auto-session"
    ---@type AutoSession.Config
    opts = {
      suppressed_dirs = { "~/", "~/Downloads", "~/Desktop", "/", "/tmp" },

      -- close tool windows before saving so they don't come back broken
      close_filetypes_on_save = { "checkhealth", "NvimTree", "undotree", "lazy", "mason" },
      pre_save_cmds = {
        function()
          pcall(vim.cmd, "NvimTreeClose")
          pcall(vim.cmd, "DiffviewClose")
        end,
      },

      purge_after_minutes = 14400, -- delete sessions of folders untouched for 10 days
      legacy_cmds = false, -- only the :AutoSession <cmd> commands, no old aliases

      session_lens = {
        picker = "telescope", -- your existing picker
        load_on_setup = false, -- don't load Telescope at startup; load it when searching
      },

      -- git_use_branch_name = true, -- optional: separate session per git branch
    },
  },
}
