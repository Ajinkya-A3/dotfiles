-- LazyDocker in a floating terminal (styled like lazygit.nvim), no plugin needed
local state = { buf = nil, win = nil }

local function open_lazydocker()
  if vim.fn.executable("lazydocker") == 0 then
    vim.notify("lazydocker not found in PATH", vim.log.levels.ERROR)
    return
  end

  -- If it's already open, hide it
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_hide(state.win)
    state.win = nil
    return
  end

  local scale = 0.9
  local width = math.floor(vim.o.columns * scale)
  local height = math.floor(vim.o.lines * scale)

  -- Reuse the running lazydocker if we only hid it
  local reuse = state.buf and vim.api.nvim_buf_is_valid(state.buf)
  if not reuse then
    state.buf = vim.api.nvim_create_buf(false, true)
  end

  state.win = vim.api.nvim_open_win(state.buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
    title = " LazyDocker ",
    title_pos = "center",
  })

  if not reuse then
    vim.fn.jobstart({ "lazydocker" }, {
      term = true,
      on_exit = function()
        -- Quitting lazydocker (q) closes the float and wipes the buffer
        if state.win and vim.api.nvim_win_is_valid(state.win) then
          vim.api.nvim_win_close(state.win, true)
        end
        if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
          vim.api.nvim_buf_delete(state.buf, { force = true })
        end
        state.buf, state.win = nil, nil
      end,
    })
    -- Let lazydocker handle <Esc> itself instead of leaving terminal mode
    vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = state.buf, nowait = true })
  end

  vim.cmd("startinsert")
end

vim.api.nvim_create_user_command("LazyDocker", open_lazydocker, { desc = "Toggle LazyDocker" })
vim.keymap.set("n", "<leader>ld", open_lazydocker, { desc = "LazyDocker" })

return {}
