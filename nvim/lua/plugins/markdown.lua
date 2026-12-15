-- lua/plugins/markdown.lua
return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons", -- icons above code blocks
  },
  ft = { "markdown" },             -- load only when a markdown file opens
  opts = {
    code = { border = "thin" },
  },
  keys = {
    { "<leader>mt", function() require("render-markdown").toggle() end,     ft = "markdown", desc = "Markdown: toggle render" },
    { "<leader>mb", function() require("render-markdown").buf_toggle() end, ft = "markdown", desc = "Markdown: toggle (buffer)" },
    { "<leader>mp", function() require("render-markdown").preview() end,    ft = "markdown", desc = "Markdown: side preview" },
  },
}
