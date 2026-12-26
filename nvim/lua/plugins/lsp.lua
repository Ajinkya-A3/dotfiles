-- lua/plugins/lsp.lua
-- mason          = installs language servers (like a package manager)
-- nvim-lspconfig = ready-made settings for each server
-- mason-lspconfig = connects the two and enables installed servers automatically
return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    "neovim/nvim-lspconfig",
    -- Installs the formatters conform.nvim uses (lua/plugins/formatting.lua),
    -- so a new machine gets them automatically. Language servers are listed
    -- further down; this list is only for non-LSP tools.
    -- lazy = false: it checks for missing tools on VimEnter (startup), so it must
    -- load before that, not later when the first file opens (e.g. plain `nvim`).
    {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      lazy = false,
      dependencies = { "mason-org/mason.nvim" }, -- mason must be set up first
      opts = { ensure_installed = { "stylua", "shfmt", "prettier" } },
    },
  },
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    -- Installed on first launch. Find more names with :Mason
    ensure_installed =  {
        "lua_ls",
        "bashls",
        "pyright",
        "ruff",
        "terraformls",
        "dockerls",
        "docker_compose_language_service",
        "yamlls",
      },
  },
  config = function(_, opts)
    -- Per-server tweaks go here, before setup
    vim.lsp.config("lua_ls", {
      settings = { Lua = { diagnostics = { globals = { "vim" } } } },
    })

    require("mason-lspconfig").setup(opts)

    -- Keymaps that only exist in buffers where a server is attached
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        local map = function(keys, fn, desc)
          vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = desc })
        end
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("gD", vim.lsp.buf.declaration, "Go to declaration")
        map("gr", "<cmd>Telescope lsp_references<CR>", "References")
        map("K", vim.lsp.buf.hover, "Hover docs")
        map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
        map("<leader>ca", vim.lsp.buf.code_action, "Code action")
      end,
    })
  end,
}
