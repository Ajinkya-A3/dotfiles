-- lua/plugins/treesitter.lua
-- Uses the "main" branch (the maintained rewrite for Neovim 0.12+).
-- Differences from the old master branch:
--   * it only installs parsers; it no longer turns on highlighting for you
--   * highlighting is started by Neovim itself (vim.treesitter.start)
--   * it does not support lazy-loading, so it loads at startup
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    -- Install parsers (runs in the background; skips ones already installed)
    require("nvim-treesitter").install({
      "bash", "python", "terraform", "hcl", "yaml", "dockerfile",
      "json", "lua", "vim", "vimdoc", "markdown", "markdown_inline",
      "html", "latex" ,
    })

    -- Custom compound filetypes reuse existing parsers
    vim.treesitter.language.register("hcl", "hcl.nomad")
    vim.treesitter.language.register("yaml", "yaml.docker-compose")
    vim.treesitter.language.register("terraform", "terraform-vars")

    -- Turn on highlighting and indentation for every file that has a parser.
    -- pcall = "try it, and stay quiet if there's no parser for this filetype"
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        if pcall(vim.treesitter.start, ev.buf) then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
