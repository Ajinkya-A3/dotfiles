-- ~/.config/nvim/init.lua
-- Entry point. Keep this file tiny: it only loads the other modules, in order.
-- require("config.options") loads lua/config/options.lua (dots become slashes).

require("config.options")    -- 1. settings + leader key (must come before plugins)
require("config.filetypes")  -- 2. filetype rules (terraform, nomad, docker compose)
require("config.keymaps")    -- 3. your own non-plugin keybindings
require("config.autocmds")   -- 4. automatic actions (yank highlight, nomad keymap)
require("config.lazy")       -- 5. plugin manager, which loads everything in lua/plugins/
