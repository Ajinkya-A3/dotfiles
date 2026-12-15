return {
  "kdheepak/lazygit.nvim",
  cmd = { "LazyGit", "LazyGitCurrentFile", "LazyGitFilter", "LazyGitFilterCurrentFile", "LazyGitConfig" },
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = {
    { "<leader>gg", "<cmd>LazyGit<CR>",                  desc = "LazyGit" },
    { "<leader>gf", "<cmd>LazyGitCurrentFile<CR>",       desc = "LazyGit (current file's repo)" },
    { "<leader>gl", "<cmd>LazyGitFilterCurrentFile<CR>", desc = "LazyGit: commits for this file" },
    { "<leader>gL", "<cmd>LazyGitFilter<CR>",            desc = "LazyGit: all commits (log)" },
  },
  init = function()
    vim.g.lazygit_floating_window_scaling_factor = 0.9
    vim.g.lazygit_floating_window_border_chars = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" }
  end,
}
