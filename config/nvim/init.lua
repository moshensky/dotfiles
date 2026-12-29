-- Set <space> as the leader key. Must happen before plugins are loaded
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Options ]] See `:help option-list`

-- Make line numbers default
vim.opt.number = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Scheduled after `UiEnter` because it can increase startup-time.
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time. Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10

-- Disable swap files
vim.opt.swapfile = false

-- Session options config
vim.o.sessionoptions = 'blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions'

-- Configure spell chck
vim.opt.spelllang = 'en_us'
vim.opt.spell = false

-- Built-in completion as you type: language server first, then words from open buffers.
--  <C-n>/<C-p> select, <C-y> accepts, <C-e> dismisses, <C-x><C-f> completes paths.
--  See `:help ins-autocompletion` and `:help lsp-completion`
vim.opt.autocomplete = true
vim.opt.complete = 'o,.,w,b'
vim.opt.completeopt = 'menuone,noselect,popup,fuzzy'

-- <CR> accepts the selected completion like <C-y>, instead of also starting a new line
vim.keymap.set('i', '<CR>', function()
  return vim.fn.complete_info({ 'selected' }).selected ~= -1 and '<C-y>' or '<CR>'
end, { expr = true, desc = 'Accept selected completion' })

-- [[ Keymaps ]] See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>qq', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>qf', vim.diagnostic.open_float, { desc = 'Open diagnostic [F]loat list' })
---@param count integer
local function diagnostic_jump(count)
  return function()
    vim.diagnostic.jump {
      count = count,
      on_jump = function(diagnostic, bufnr)
        if diagnostic then
          vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
        end
      end,
    }
  end
end
vim.keymap.set('n', '<leader>qn', diagnostic_jump(1), { desc = 'Diagnostic goto [N]ext' })
vim.keymap.set('n', '<leader>qp', diagnostic_jump(-1), { desc = 'Diagnostic goto [P]revious' })

--  Control the size of splits (heigth/width)
vim.keymap.set('n', '<M-h>', '<c-w>5<')
vim.keymap.set('n', '<M-l>', '<c-w>5>')
vim.keymap.set('n', '<M-j>', '<c-W>+') -- taler
vim.keymap.set('n', '<M-k>', '<c-W>-') -- shorter

-- Open the current file in Obsidian, which draws Mermaid diagrams with its own renderer.
--  Obsidian reads the file from disk, and only opens files that are inside one of its vaults
vim.keymap.set('n', '<leader>o', function()
  local file = vim.api.nvim_buf_get_name(0)
  if not vim.fs.root(file, '.obsidian') then
    vim.notify('Not inside an Obsidian vault: ' .. file, vim.log.levels.WARN)
    return
  end
  vim.ui.open('obsidian://open?path=' .. vim.uri.encode(file, 'rfc2396'))
end, { desc = '[O]pen in Obsidian' })

-- Exit terminal mode in the builtin terminal. Otherwise, you normally need to press <C-\><C-n>
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- cspell keymaps
vim.api.nvim_create_user_command('CspellAddWord', function()
  local word = vim.fn.expand '<cword>'
  -- NB! keep in sync with the one in `lint.lua`
  local cspell_global_dictionary = vim.fn.expand '$HOME/.config/cspell/global.txt'

  local file = io.open(cspell_global_dictionary, 'a')
  if file then
    file:write(word .. '\n')
    file:close()
    vim.notify("Word '" .. word .. "' added to cspell dictionary.", vim.log.levels.INFO)

    -- Re-run the linter so the diagnostic for the word goes away
    require('lint').try_lint()
  else
    vim.notify('Failed to open cspell dictionary file.', vim.log.levels.ERROR)
  end
end, {})

vim.keymap.set('n', 'zg', ':CspellAddWord<CR>', { desc = 'Add word to cspell dictionary' })

-- [[ Autocommands ]] See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Set correct comment style for Terraform/OpenTofu files
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'terraform', 'hcl', 'tf' },
  callback = function()
    vim.bo.commentstring = '# %s'
  end,
})

-- Compose files get their own filetype, which the compose language server attaches to
vim.filetype.add {
  pattern = {
    ['.*/docker%-compose[%w%.%-]*%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%.[%w%-]+%.ya?ml'] = 'yaml.docker-compose',
  },
}

-- [[ Plugins ]] `:Lazy` shows their status, `:Lazy update` updates them
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  { -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
    },
  },

  -- Highlight todo, notes, etc in comments
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },

  require 'kickstart.plugins.autoformat',
  require 'kickstart.plugins.lint',
  require 'kickstart.plugins.lsp',
  require 'kickstart.plugins.tools',

  --  Load plugins from `lua/custom/plugins/*.lua`
  { import = 'custom.plugins' },
}, {
  ui = {
    size = { width = 1.0, height = 1.0 },
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
