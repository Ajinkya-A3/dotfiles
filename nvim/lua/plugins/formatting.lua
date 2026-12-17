-- lua/plugins/formatting.lua
return {
  "stevearc/conform.nvim",
  keys = {
    {
      "<leader>fm",
      function() require("conform").format({ lsp_fallback = true }) end,
      desc = "Format file",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      python = { "ruff_organize_imports", "ruff_format" },
      terraform = { "terraform_fmt" },
      ["terraform-vars"] = { "terraform_fmt" },
      ["hcl.nomad"] = { "nomad_fmt" },
      yaml = { "prettier" },
    },

    -- conform has no built-in Nomad formatter, so we define one.
    -- conform saves the buffer to a temporary file, runs the command on it
    -- ($FILENAME is that temp file), then loads the formatted result back.
    formatters = {
      nomad_fmt = {
        command = "nomad",
        args = { "fmt", "$FILENAME" },
        stdin = false,
      },
    },
  },
}
