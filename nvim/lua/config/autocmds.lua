-- lua/config/autocmds.lua
-- Things that happen automatically on events.

local autocmd = vim.api.nvim_create_autocmd

-- One group for the general autocmds. clear = true wipes the group's old
-- autocmds first, so re-sourcing this file (:so %) doesn't register duplicates.
local group = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- Briefly highlight text after yanking
autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ timeout = 200 }) end,
})

-- Show diagnostic messages at the end of the line
vim.diagnostic.config({ virtual_text = true })

-- Nomad: validate the current job file with <leader>nv
-- (only active in buffers with filetype hcl.nomad)
autocmd("FileType", {
  group = group,
  pattern = "hcl.nomad",
  callback = function(ev)
    -- %:S = current file path, shell-quoted, so paths with spaces work
    vim.keymap.set("n", "<leader>nv", "<cmd>w | !nomad job validate %:S<CR>",
      { buffer = ev.buf, desc = "Nomad: validate job" })
  end,
})


-- Autosave (VS Code style): save when leaving insert mode, changing text
-- in normal mode, switching buffers, or switching away from Neovim
local autosave = vim.api.nvim_create_augroup("AutoSave", { clear = true })

-- Save one buffer if it is a real, writable file with unsaved changes
local function save(buf)
  if vim.api.nvim_buf_is_valid(buf)
    and vim.bo[buf].modified                     -- has unsaved changes
    and vim.bo[buf].buftype == ""                -- real file (not terminal/telescope/oil)
    and vim.api.nvim_buf_get_name(buf) ~= ""     -- has a filename
    and not vim.bo[buf].readonly                 -- is writable
  then
    vim.api.nvim_buf_call(buf, function()
      -- pcall instead of silent!: "silent" hides the "written" message,
      -- but real errors (permission denied, missing folder, disk full)
      -- are caught and shown, so a failed save is never silent
      local ok, err = pcall(vim.cmd, "silent write")
      if not ok then
        vim.notify("Autosave failed: " .. err, vim.log.levels.WARN)
      end
    end)
  end
end

-- Save the buffer that triggered the event
autocmd({ "InsertLeave", "TextChanged", "BufLeave" }, {
  group = autosave,
  callback = function(args) save(args.buf) end,
})

-- Leaving Neovim for another app: save every modified buffer, not just the
-- current one (like VS Code's "onWindowChange").
-- Needs focus reporting from the terminal; in tmux: set -g focus-events on
autocmd("FocusLost", {
  group = autosave,
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      save(buf)
    end
  end,
})

-- Coming back to Neovim or switching buffers: check whether files changed on
-- disk (git checkout, another editor) and reload them (needs autoread, set in
-- options.lua), so autosave doesn't overwrite those changes with an old copy.
-- Skipped in the command-line window (q:), where :checktime is not allowed.
autocmd({ "FocusGained", "BufEnter" }, {
  group = autosave,
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})
