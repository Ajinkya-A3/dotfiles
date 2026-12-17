return {
  'akinsho/toggleterm.nvim',
  version = '*',
  config = function()
    require('toggleterm').setup({
      direction = 'float',
      open_mapping = [[<A-\>]],
      insert_mappings = true,
      terminal_mappings = true,
      shade_terminals = true,
    })

    local Terminal = require('toggleterm.terminal').Terminal

    -- What is running in a terminal right now (like VS Code tab titles):
    -- the shell's newest child process, e.g. "npm run dev"; "zsh" when idle.
    -- Runs only when the picker opens, so it costs nothing in the background.
    local function term_title(t)
      local shell = vim.fn.fnamemodify(vim.o.shell, ':t')
      local ok, shell_pid = pcall(vim.fn.jobpid, t.job_id)
      if not ok or not shell_pid then return shell end
      -- skip prompt helpers (starship runs briefly every time the prompt is drawn)
      local pid
      for _, k in ipairs(vim.api.nvim_get_proc_children(shell_pid)) do
        local p = vim.api.nvim_get_proc(k)
        if p and p.name ~= 'starship' then pid = k end
      end
      if not pid then return shell end
      local f = io.open('/proc/' .. pid .. '/cmdline', 'r')
      if f then
        local cmd = f:read('*a'):gsub('%z', ' '):gsub('%s+$', '')
        f:close()
        if cmd ~= '' then
          -- show "node server.js" instead of "/usr/bin/node server.js"
          return (cmd:gsub('^%S*/', ''))
        end
      end
      local proc = vim.api.nvim_get_proc(pid)
      return proc and proc.name or shell
    end

    -- Telescope picker of live terminals, with output preview
    local function pick_terminal()
      local terms = require('toggleterm.terminal').get_all()
      if #terms == 0 then
        vim.notify('No terminals open')
        return
      end
      if vim.b.toggle_number then vim.cmd('close') end  -- hide current terminal first

      local pickers = require('telescope.pickers')
      local finders = require('telescope.finders')
      local previewers = require('telescope.previewers')
      local conf = require('telescope.config').values
      local actions = require('telescope.actions')
      local action_state = require('telescope.actions.state')

      pickers.new({}, {
        prompt_title = 'Terminals',
        finder = finders.new_table({
          results = terms,
          entry_maker = function(t)
            local title = t.display_name or term_title(t)  -- a manual :ToggleTermSetName wins
            local dir = vim.fn.fnamemodify(t.dir or '', ':~')
            local name = title .. '  ' .. dir
            return { value = t, display = t.id .. ': ' .. name, ordinal = t.id .. ' ' .. name }
          end,
        }),
        sorter = conf.generic_sorter({}),
        previewer = previewers.new_buffer_previewer({
          define_preview = function(self, entry)
            local lines = vim.api.nvim_buf_get_lines(entry.value.bufnr, 0, -1, false)
            while #lines > 0 and lines[#lines] == '' do table.remove(lines) end  -- trim blank tail
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
            pcall(vim.api.nvim_win_set_cursor, self.state.winid, { math.max(#lines, 1), 0 })  -- show latest output
          end,
        }),
        attach_mappings = function(prompt_bufnr)
          actions.select_default:replace(function()
            local entry = action_state.get_selected_entry()
            actions.close(prompt_bufnr)
            entry.value:open()
          end)
          return true
        end,
      }):find()
    end

    -- Hide the current terminal, then open a fresh one (so floats don't stack)
    local function new_terminal()
      if vim.b.toggle_number then vim.cmd('close') end
      Terminal:new():toggle()
    end

    -- Switch to the next (step 1) / previous (step -1) terminal, wrapping around
    local function cycle_terminal(step)
      local terms = require('toggleterm.terminal').get_all()
      if #terms == 0 then return vim.notify('No terminals open') end
      table.sort(terms, function(a, b) return a.id < b.id end)

      local cur, idx = vim.b.toggle_number, 0
      for i, t in ipairs(terms) do
        if t.id == cur then idx = i end
      end

      local target
      if idx == 0 then -- not in a terminal → first / last
        target = step > 0 and terms[1] or terms[#terms]
      else
        if #terms == 1 then return end -- only one, nothing to switch to
        target = terms[(idx - 1 + step) % #terms + 1]
        vim.cmd('close') -- hide current before showing the next
      end
      target:open()
      vim.notify(target.id .. ': ' .. (target.display_name or term_title(target)))
    end

    -- Kill the terminal you are in (stops whatever runs in it and removes it from the list)
    local function kill_terminal()
      local id = vim.b.toggle_number
      if not id then return vim.notify('Not in a terminal') end
      local t = require('toggleterm.terminal').get(id)
      if not t then return end
      local title = t.display_name or term_title(t)
      t:shutdown()
      vim.notify('Killed ' .. id .. ': ' .. title)
    end

    -- All work both outside and inside a terminal
    vim.keymap.set({ 'n', 't' }, '<A-n>', new_terminal, { desc = 'New terminal' })
    vim.keymap.set({ 'n', 't' }, '<A-l>', pick_terminal, { desc = 'List terminals' })
    vim.keymap.set({ 'n', 't' }, '<A-j>', function() cycle_terminal(1) end, { desc = 'Next terminal' })
    vim.keymap.set({ 'n', 't' }, '<A-k>', function() cycle_terminal(-1) end, { desc = 'Previous terminal' })
    vim.keymap.set({ 'n', 't' }, '<A-c>', kill_terminal, { desc = 'Kill current terminal' })
  end,
}
