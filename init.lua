--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|       ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.opt.spelloptions = 'noplainbuffer,camel'

vim.g.sql_type_default = 'mysql'

-- Experimental built-in messages/cmdline UI (Neovim 0.12+); required by tiny-cmdline.nvim
require('vim._core.ui2').enable {}

-- Use the faster php_only treesitter parser for PHP files (2.5x faster — skips HTML injection overhead)
-- Pure PHP files (classes, commands, etc.) don't need the HTML-aware parser
-- Disabled: breaks nvim-treesitter-textobjects [[/]] function navigation in PHP buffers
-- (parser:trees() returns empty before move() can query, so the keymap silently no-ops)
-- vim.treesitter.language.register('php_only', 'php')

-- disable automatic conversion of emoji characters to full-width? Might resolve some issues with
-- emoji-icon-theme and cmp?
-- 🐂
vim.g.emoji = 0
-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Bernie's Setting Option to allow .nvimrc or .nvim.lua ]]
vim.opt.exrc = true

vim.opt.diffopt:append 'iwhiteall' -- iwhite, iwhiteall ignore all whitespace
-- vim.opt.diffopt:remove 'iwhiteall' -- iwhite, iwhiteall ignore all whitespace

-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Always too little too late
vim.opt.backup = true

-- https://github.com/andymass/vim-matchup?tab=readme-ov-file#interoperability
vim.g.loaded_matchit = 1

-- Disable netrw. neo-tree, mini.files, ranger.nvim and snacks.explorer all
-- cover file browsing; netrw was still sourcing its plugin file and installing
-- a `BufEnter *` handler (group FileExplorer) on every buffer for nothing.
-- Must be set before plugins load.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Append backup files with timestamp
--https://toddknutson.bio/posts/how-to-enable-neovim-undo-backup-and-swap-files-when-switching-linux-groups/
vim.api.nvim_create_autocmd('BufWritePre', {
  callback = function()
    local extension = '~' .. vim.fn.strftime '%Y-%m-%d-%H%M%S'
    vim.o.backupext = extension
  end,
})

vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter', 'WinResized' }, {
  callback = function()
    vim.o.scroll = math.floor(0.33 * vim.fn.winheight(0))
  end,
})

-- Open PDFs in system viewer (disabled - use O in neo-tree for system viewer)
-- This was triggering Okular during neo-tree preview
-- vim.api.nvim_create_autocmd('BufReadCmd', {
--   pattern = '*.pdf',
--   callback = function()
--     vim.fn.system { 'xdg-open', vim.fn.expand '%:p' }
--     vim.cmd 'bdelete'
--   end,
-- })

-- Fix: lazy.nvim's BufReadPost handler fires before Neovim's filetypedetect
-- catch-all and poisons the global did_filetype() flag during plugin loading.
-- The catch-all uses :setf which is a no-op when did_filetype()=1, leaving
-- filetype blank. Re-running detection in vim.schedule (after event processing
-- completes and did_filetype resets) resolves it.
vim.api.nvim_create_autocmd('BufReadPost', {
  group = vim.api.nvim_create_augroup('kickstart-ft-fix', { clear = true }),
  callback = function(ev)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].filetype == '' and vim.bo[ev.buf].buftype == '' and vim.api.nvim_buf_get_name(ev.buf) ~= '' then
        vim.cmd 'filetype detect'
      end
    end)
  end,
})

-- json/jsonc/vue/xml fold settings moved to after/ftplugin/{json,jsonc,vue,xml}.lua

vim.filetype.add {
  extension = {
    ctp = 'php', -- CakePHP templates → use PHP ftplugin (was a BufEnter autocmd)
  },
  pattern = {
    ['%.env[%.%w]*'] = 'config',
  },
}

vim.filetype.add {
  extension = {
    bru = 'bruno',
  },
}

-- systemd unit files outside a */systemd/* path (e.g. ~/work/dotfiles/system-fixes/)
-- get no filetype from Neovim's built-in rule, so systemd_lsp never starts. Sniff the
-- content for a unit section header rather than trusting the extension alone:
-- D-Bus activation files are also *.service but start with [D-BUS Service].
do
  local unit_sections = {
    Unit = true,
    Install = true,
    Service = true,
    Socket = true,
    Timer = true,
    Mount = true,
    Automount = true,
    Swap = true,
    Path = true,
    Slice = true,
    Scope = true,
  }
  local function systemd_unit(_, bufnr)
    if not bufnr then
      return
    end
    for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 30, false)) do
      local section = line:match '^%s*%[([%w ]+)%]'
      if section then
        return unit_sections[section] and 'systemd' or nil
      end
    end
  end
  local ext = {}
  for _, e in ipairs { 'service', 'socket', 'timer', 'target', 'mount', 'automount', 'swap', 'path', 'slice' } do
    ext[e] = systemd_unit
  end
  vim.filetype.add { extension = ext }
end

-- In init.lua
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'sh', 'bash', 'zsh' },
  callback = function()
    -- vim.api.nvim_set_hl(0, 'Comment', { fg = '#87CEEB' })
    -- vim.api.nvim_set_hl(0, 'Comment', { fg = '#6B9DC0' }) -- Muted blue
    vim.api.nvim_set_hl(0, 'Comment', { fg = '#5F8AA8' }) -- Steel blue
    -- vim.api.nvim_set_hl(0, 'Comment', { fg = '#4A7B9D' }) -- Slate blue
    -- vim.api.nvim_set_hl(0, 'Comment', { fg = '#6B8E9E' }) -- Dusty blue
    -- Test with :highlight Comment guifg=#5F8AA8
  end,
})

vim.filetype.add {
  extension = {
    caddy = 'caddy',
  },
  filename = {
    Caddyfile = 'caddy',
  },
}
vim.g.lazyvim_php_lsp = 'intelephense'

-- set to `true` to follow the main branch
-- you need to have a working rust toolchain to build the plugin
-- in this case.
vim.g.lazyvim_blink_main = true

--[[ 
-- Lua function to check composer.json for laravel/framework dependency
-- Example usage
      if is_laravel_in_composer() then
  -- Handle Laravel specific configuration ]]
function IsLaravelInComposer()
  local composer_path = vim.fn.getcwd() .. '/composer.json'
  if vim.fn.filereadable(composer_path) == 1 then
    local file_content = table.concat(vim.fn.readfile(composer_path), '\n')
    -- Simple string search (you could use a JSON parser for a more robust check)
    if file_content:find 'laravel/framework' then
      return true
    end
  end
  return false
end

-- php/ctp fold + indent + colorcolumn settings moved to after/ftplugin/php.lua

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWinEnter' }, {
  pattern = { '*.md', '*.log', '*.txt', '*.output', '*.[ct]sv' },
  callback = function()
    vim.opt_local.iskeyword:append '-' -- lua vim.opt_local.iskeyword:remove '-'
    -- print [[+++ appended '-' to iskeyword!]]
    vim.opt_local.colorcolumn = { 80, 100 }
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    vim.opt_local.textwidth = 80
    vim.opt_local.formatoptions:append 't' -- auto-wrap text
  end,
})

-- Backup and undo directories below.
-- Cleanup is handled by a weekly cron job (Sundays 04:30) — see:
--   ~/work/dotfiles/system-fixes/nvim-vim-cleanup/
-- That fix prevents ~/.backupdir and ~/.undodir from accumulating
-- indefinitely (which is both a disk-space and a privacy issue, since
-- undo files contain text snippets of every edit).
-- Retention: 30 days for backupdir, 90 days for undodir. Tunable via
-- env vars BACKUP_RETENTION_DAYS / UNDO_RETENTION_DAYS.

if vim.fn.isdirectory(vim.env.HOME .. '/.backupdir') == 0 then
  -- vim.fn.mkdir(vim.env.HOME .. '/.backupdir')
  if vim.fn.mkdir(vim.env.HOME .. '/.backupdir') ~= 1 then
    print 'Could not create backupdir'
    vim.fn.mkdir(vim.fn.expand '~/tmp')
  end
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function()
    local title = vim.w.quickfix_title or ''
    vim.wo.statusline = '%t ' .. title .. ' %l/%L'

    -- d = open entry and diff against HEAD (useful after :0Gclog)
    vim.keymap.set('n', 'd', function()
      local line = vim.api.nvim_win_get_cursor(0)[1]
      vim.cmd('cc ' .. line)
      vim.cmd 'Gvdiffsplit @'
    end, { buffer = true, desc = 'Open and diff vs HEAD' })
  end,
})

vim.api.nvim_create_autocmd('QuickFixCmdPost', {
  pattern = { 'grep', 'vimgrep', 'make' },
  callback = function()
    vim.cmd 'copen'
  end,
})

-- Trailing // encodes each file's full path into the backup name, so same-named
-- files from different projects don't collide.
vim.opt.backupdir = { vim.env.HOME .. '/.backupdir//', vim.fn.expand '~/tmp' .. '//', '/tmp//' }

vim.opt.backupskip = { '*.csv', '.env', 'envvars' }

-- Make line numbers default
vim.opt.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
vim.opt.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Check `:h clipboard-osc52` for more detail
-- 2025-07-01
-- vim.g.clipboard = 'osc52'

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
if vim.fn.isdirectory(vim.env.HOME .. '/.undodir') == 0 then
  if vim.fn.mkdir(vim.env.HOME .. '/.undodir') ~= 1 then
    print 'Could not create undodir'
    vim.fn.mkdir(vim.fn.expand '~/tmp/.undodir')
  end
end
-- Trailing // encodes the full path into the undo file name (avoids collisions
-- between same-named files in different directories).
vim.opt.undodir = vim.env.HOME .. '/.undodir//'
vim.opt.undofile = true

-- Files on the encrypted /data partition keep their undo, backup and swap there.
require('custom.encrypted_state').setup()

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
-- vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣', eol = '↲' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
-- vim.opt.scrolloff = 10
vim.opt.scrolloff = 6

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- terminal bindings - these seem to already be there
-- vim.keymap.set('t', '<C-h>', '<C-\\><C-N><C-w>h', { desc = 'Move focus to the left window' })
-- tmap <C-h> <C-\><C-N><C-h>
-- tmap <C-l> <C-\><C-N><C-l>
-- tmap <C-j> <C-\><C-N><C-j>
-- tmap <C-k> <C-\><C-N><C-k>

-- [[ Bernie's proto-macros ]]
vim.keymap.set('n', 'sasa', 'bhylep', { desc = 'Do search for wrapping character at beginning and past at end' })
vim.keymap.set('ca', 'evv', 'e ~/.vimrc.27Aug24', { desc = 'Edit .vimrc' })

-- Map buffer navigation to an alternative (e.g., <leader>bn and <leader>bp)
-- This is so nvim-treesitter-textobjects can use ]b, ]B etc.
-- Unmap the default buffer navigation keymaps
vim.keymap.del('n', ']b')
vim.keymap.del('n', '[b')
vim.keymap.del('n', ']B')
vim.keymap.del('n', '[B')
vim.keymap.set('n', '<leader>bn', ':bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bp', ':bprevious<CR>', { desc = 'Previous buffer' })

-- [[ Grep configuration with ripgrep ]]
-- Use ripgrep for :grep with vimgrep-compatible output
-- The grepformat handles both match lines (file:line:col:text) and context lines (file-line-text)
-- This allows -A/-B/-C context flags to work with quickfix navigation (Ctrl-J/K)
vim.opt.grepprg = 'rg --vimgrep --no-heading --smart-case'
vim.opt.grepformat = '%f:%l:%c:%m,%f-%l-%m'
-- Usage: :grep pattern        (basic search)
--        :grep -A3 pattern    (3 lines after each match)
--        :grep -B2 pattern    (2 lines before each match)
--        :grep -C3 pattern    (3 lines before and after)

--[[ 
-- For vimscript users, the equivalent configuration is:
--"Grep configuration with context line support for quickfix navigation
" Supports -A/-B/-C flags with Ctrl-J/K navigation
if executable('rg')
" Use ripgrep if available
set grepprg=rg\ --vimgrep\ --no-heading\ --smart-case
set grepformat=%f:%l:%c:%m,%f-%l-%m
else
" Fall back to GNU grep with recursive search
set grepprg=grep\ -rn\ --include='*'
set grepformat=%f:%l:%m,%f-%l-%m
endif ]]

-- vim.keymap.set('c', 'Et', '<cmd>:bot split | term<CR>', { desc = 'Open [T]erminal Below' })
-- vim.keymap.set('c', 'Etv', '<cmd>:vert split | term<CR>', { desc = 'Open [T]erminal Vert' })

-- https://stackoverflow.com/questions/2921752/limiting-search-scope-for-code-in-vim
-- v i { <ESC> /\%Vsearch-term

-- [[ Bernie's buffer-scoped things ]]
--
-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    -- vim.highlight.on_yank()
    vim.hl.on_yank()
  end,
})

-- Run external command and show output in :messages and noice history
-- Usage: :Sh external_ip   or   :Sh ls -la
vim.api.nvim_create_user_command('Sh', function(opts)
  local output = vim.fn.system(opts.args)
  output = output:gsub('\n$', '') -- trim trailing newline
  vim.api.nvim_echo({ { output } }, true, {}) -- true = add to :messages history
  vim.notify(output, vim.log.levels.INFO)
end, { nargs = '+', desc = 'Run shell command and show output in messages/noice' })

-- Allow a local config to override general LSP setup
local project_config_path = vim.fn.getcwd() .. '/.nvim.lua'
if vim.fn.filereadable(project_config_path) == 1 then
  -- local ok, err = pcall(vim.cmd, 'source ' .. project_config_path)
  -- vim.cmd('source ' .. project_config_path)
  local ok, err = pcall(function()
    vim.cmd('source ' .. project_config_path)
  end)
  if not ok then
    vim.notify('Error loading .nvim.lua: ' .. err, vim.log.levels.ERROR)
  else
    -- vim.notify 'Found a local .nvim.lua in this project'
  end
end

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

vim.opt.completeopt = { 'menu', 'menuone', 'noinsert', 'popup' }

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update

-- Git-branches picker with a live remote toggle. <leader>gb opens it
-- local-only, <leader>gB opens it with remotes; inside the picker <C-r>
-- flips remote on/off without leaving — it closes and reopens with the other
-- setting, carrying your typed filter across via default_text. `local function`
-- (not `local x = function`) so the toggle can recurse into itself. The <C-r>
-- map is scoped to this picker only, so it never shadows register-paste
-- elsewhere.
local function telescope_git_branches(show_remote, query)
  local actions = require 'telescope.actions'
  local action_state = require 'telescope.actions.state'
  require('telescope.builtin').git_branches {
    show_remote_tracking_branches = show_remote,
    default_text = query,
    attach_mappings = function(_, map)
      -- Describe what the toggle will DO from the current state, so telescope's
      -- `?` help (and which-key) shows it instead of "<anonymous>".
      local toggle_desc = show_remote and 'Hide remote branches' or 'Show remote branches'
      map({ 'i', 'n' }, '<C-r>', function(prompt_bufnr)
        local q = action_state.get_current_line()
        actions.close(prompt_bufnr)
        telescope_git_branches(not show_remote, q)
      end, { desc = toggle_desc })
      return true -- keep telescope's default mappings
    end,
  }
end

require('lazy').setup {
  defaults = { lazy = true },
  ui = {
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
    custom_keys = {
      ['<localleader>l'] = {
        function(plugin)
          require('lazy.util').float_term({ 'lazygit', 'log' }, {
            cwd = plugin.dir,
          })
        end,
        desc = 'Open lazygit log',
      },
      ['<localleader>i'] = {
        function(plugin)
          local Util = require 'lazy.util'
          Util.notify(vim.inspect(plugin), {
            title = 'Inspect ' .. plugin.name,
            lang = 'lua',
          })
        end,
        desc = 'Inspect Plugin',
      },
      ['<localleader>t'] = {
        function(plugin)
          require('lazy.util').float_term(nil, {
            cwd = plugin.dir,
          })
        end,
        desc = 'Open terminal in plugin dir',
      },
    },
  },
  performance = {
    rtp = {
      disabled_plugins = {
        'gzip',
        'netrwPlugin',
        'tarPlugin',
        'tohtml',
        'tutor',
        'zipPlugin',
      },
    },
  },

  -- NOTE: Plugins can be added with a link (or for a github repo: 'owner/repo' link).
  { 'NMAC427/guess-indent.nvim', event = 'BufReadPost', opts = {} }, -- Detect tabstop and shiftwidth automatically

  -- NOTE: Plugins can also be added by using a table,
  -- with the first argument being the link and the following
  -- keys can be used to configure plugin behavior/loading/etc.
  --
  -- Use `opts = {}` to force a plugin to be loaded.
  --

  -- Here is a more advanced example where we pass configuration
  -- options to `gitsigns.nvim`. This is equivalent to the following Lua:
  --    require('gitsigns').setup({ ... })
  --
  -- See `:help gitsigns` to understand what the configuration keys do
  { -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    event = 'BufReadPost',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
        untracked = { text = '┆' },
      },
    },
  },

  -- NOTE: Plugins can also be configured to run Lua code when they are loaded.
  --
  -- This is often very useful to both group configuration, as well as handle
  -- lazy loading plugins that don't need to be loaded immediately at startup.
  --
  -- For example, in the following configuration, we use:
  --  event = 'VimEnter'
  --
  -- which loads which-key before all the UI elements are loaded. Events can be
  -- normal autocommands events (`:help autocmd-events`).
  --
  -- Then, because we use the `config` key, the configuration only runs
  -- after the plugin has been loaded:
  --  config = function() ... end

  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VimEnter', -- Sets the loading event to 'VimEnter'
    opts = {
      triggers = {
        { '<auto>', mode = 'nxsot' }, -- default auto-detection
        { ',', mode = { 'n', 'v' } }, -- also trigger on ,
      },
      icons = {
        -- set icon mappings to true if you have a Nerd Font
        mappings = vim.g.have_nerd_font,
        -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
        -- default whick-key.nvim defined Nerd Font icons, otherwise define a string table
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- Document existing key chains
      spec = {
        { '<leader>b', group = '[B]uffer / [B]ookmarks', mode = { 'n', 'x' } },
        { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
        { '<leader>d', group = '[D]ocument' },
        { '<leader>f', group = '[F]ile or [F]zf' },
        { '<leader>g', group = '[G]it' },
        { '<leader>h', group = '[H] (harpoon)', mode = { 'n', 'v' } },
        { '<leader>i', group = 'G[I]tsigns (gitsigns)', mode = { 'n', 'v' } },
        { '<leader>j', group = '[J]son / convert', mode = { 'n', 'x' } },
        { '<leader>n', group = '[N]oice' },
        { '<leader>r', group = '[R]ename' },
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>w', group = '[W]orkspace' },
        { '<leader>y', group = '[Y]ours' },
        { '<leader>/', group = '[/] searches' },
        { ',', group = '[,] comma-prefix' },
      },
    },
    -- See `:help which-key` for more information
    keys = {
      {
        '<leader>?',
        function()
          require('which-key').show { global = false }
        end,
        desc = 'Buffer Local Keymaps (which-key)',
      },
    },
  },

  -- NOTE: Plugins can specify dependencies.
  --
  -- The dependencies are proper plugin specifications as well - anything
  -- you do for a plugin at the top level, you can do for a dependency.
  --
  -- Use the `dependencies` key to specify the dependencies of a particular plugin

  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    cmd = { 'Telescope' },
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- If encountering errors, see telescope-fzf-native README for installation instructions
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
      -- Pinned to a master commit, not a tag: the newest tag (v1.1.0, 2024-06) still calls
      -- vim.tbl_flatten, which Nvim 0.13 removes. The fix landed on master 2026-04-08 but was
      -- never tagged, so a semver `version` pin can never reach it. Master is only 6 commits
      -- ahead of v1.1.0 (11 lines of code), so tracking it here is low-risk.
      { 'nvim-telescope/telescope-live-grep-args.nvim', commit = '53e9df55b3651dd7cf77e172f1e8c9a17407acca' },
    },
    keys = {
      -- Core search
      {
        "<leader>s'",
        function()
          require('telescope.builtin').marks()
        end,
        desc = [[[S]earch [']Marks]],
      },
      {
        '<leader>sh',
        function()
          require('telescope.builtin').help_tags()
        end,
        desc = '[S]earch [h]elp',
      },
      {
        '<leader>sH',
        function()
          require('telescope.builtin').search_history()
        end,
        desc = '[S]earch [H]istory',
      },
      {
        '<leader>sk',
        function()
          require('telescope.builtin').keymaps()
        end,
        desc = '[S]earch [K]eymaps',
      },
      {
        '<leader>sf',
        function()
          require('telescope.builtin').find_files()
        end,
        desc = '[S]earch [F]iles',
      },
      {
        '<leader>sF',
        function()
          require('telescope.builtin').find_files { hidden = true, no_ignore = true, prompt_title = 'Find Files (hidden, no_ignore)' }
        end,
        desc = '[S]earch [F]iles (hidden)',
      },
      {
        '<leader>sp',
        function()
          local dir = vim.fn.input('Directory: ', '~/', 'dir')
          if dir == '' then
            return
          end
          local path = vim.fn.expand(dir)
          local actions = require 'telescope.actions'

          -- Prune giant cache/build trees so searching big roots (e.g. ~) stays fast.
          -- NB: no --follow / --no-ignore here; over ~ those re-walk ~1M cache files
          -- and chase symlink loops, which is what made this hang.
          local prune = { '.cache', '.local', '.npm', '.cargo', '.rustup', 'go', 'node_modules', '.git' }
          local function find_command(hidden)
            local c = { 'fd', '--type', 'f' }
            if hidden then
              table.insert(c, '--hidden')
            end
            for _, p in ipairs(prune) do
              table.insert(c, '--exclude')
              table.insert(c, p)
            end
            return c
          end

          local open
          open = function(hidden)
            require('telescope.builtin').find_files {
              cwd = path,
              find_command = find_command(hidden),
              prompt_title = ('Find Files in %s  [%s]'):format(dir, hidden and 'hidden:on' or 'hidden:off'),
              attach_mappings = function(_, map)
                map({ 'i', 'n' }, '<C-h>', function(prompt_bufnr)
                  actions.close(prompt_bufnr)
                  open(not hidden)
                end)
                return true
              end,
            }
          end

          open(false) -- start with dotfiles hidden; <C-h> toggles them on/off
        end,
        desc = '[S]earch [P]ath (fuzzy find files in a typed dir; <C-h> toggles hidden)',
      },
      {
        '<leader>ss',
        function()
          require('telescope.builtin').builtin()
        end,
        desc = '[S]earch [S]elect Telescope',
      },
      {
        '<leader>sc',
        function()
          require('telescope.builtin').lsp_document_symbols()
        end,
        desc = '[S]earch [C]urrent Buffer Tags (lsp_document_symbols)',
      },
      {
        '<leader>sm',
        function()
          require('telescope.builtin').man_pages()
        end,
        desc = '[S]earch [M]an pages',
      },
      {
        '<leader>sw',
        function()
          require('telescope.builtin').grep_string()
        end,
        desc = '[S]earch current [W]ord',
      },
      {
        '<leader>s*',
        function()
          require('telescope.builtin').grep_string { additional_args = { '--hidden', '--no-ignore' }, prompt_title = 'Grep Word (hidden, no_ignore)' }
        end,
        desc = '[S]earch current word [*] (hidden)',
      },
      {
        '<leader>sg',
        function()
          require('telescope.builtin').live_grep { results_title = 'Search by Live Grep' }
        end,
        desc = '[S]earch by [/G]rep',
      },
      {
        '<leader>sG',
        function()
          require('telescope.builtin').live_grep { additional_args = { '--hidden', '--no-ignore' }, prompt_title = 'Live Grep (hidden, no_ignore)' }
        end,
        desc = '[S]earch by [G]rep (hidden)',
      },
      {
        '<leader>sd',
        function()
          require('telescope.builtin').diagnostics()
        end,
        desc = '[S]earch [D]iagnostics',
      },
      {
        '<leader>sr',
        function()
          require('telescope.builtin').resume()
        end,
        desc = '[S]earch [R]esume',
      },
      {
        '<leader>sO',
        function()
          require('telescope.builtin').vim_options()
        end,
        desc = '[S]earch vim_[O]ptions',
      },
      {
        '<leader>s.',
        function()
          require('telescope.builtin').oldfiles { only_cwd = true, prompt_title = 'Cwd: Recent Files' }
        end,
        desc = '[S]earch Recent Files ("." for repeat)',
      },
      {
        '<leader>s:',
        function()
          require('telescope.builtin').command_history()
        end,
        desc = '[S]earch [:]Command [H]istory',
      },
      {
        '<leader>so',
        function()
          require('telescope.builtin').live_grep { grep_open_files = true, prompt_title = 'Live Grep in Open Files', results_title = 'Live Grep Open Files' }
        end,
        desc = '[S]earch in [O]pen Files (live_grep)',
      },
      {
        '<leader>sn',
        function()
          require('telescope.builtin').find_files { cwd = vim.fn.stdpath 'config' }
        end,
        desc = '[S]earch [N]eovim files',
      },
      {
        '<leader>sb',
        function()
          require('telescope.builtin').current_buffer_fuzzy_find { prompt_title = 'Current Buffer Fuzzy', results_title = 'Results Buffer Fuzzy' }
        end,
        desc = '[S]earch [B]uffer',
      },
      {
        '<leader>sW',
        function()
          -- Hide third-party code here; <leader>ws searches everything. Vendor stays in the
          -- LSP index so go-to-definition and completion still work for library code.
          local ignore = vim.list_extend({ '/vendor/' }, require('telescope.config').values.file_ignore_patterns or {})
          require('telescope.builtin').lsp_dynamic_workspace_symbols { file_ignore_patterns = ignore }
        end,
        desc = '[S]earch [W]orkspace Symbols (no vendor)',
      },
      -- Buffers
      {
        '<leader><leader>',
        function()
          require('telescope.builtin').buffers()
        end,
        desc = '[ ] Find existing buffers',
      },
      -- Git
      {
        '<leader>gb',
        function()
          -- Local branches only — the everyday branch-switch. Press <C-r> in
          -- the picker to toggle remotes on. See telescope_git_branches above.
          telescope_git_branches(false)
        end,
        desc = '[G]it [B]ranches (local; <C-r> toggles remote)',
      },
      {
        '<leader>gB',
        function()
          telescope_git_branches(true)
        end,
        desc = '[G]it [B]ranches (all; <C-r> toggles remote)',
      },
      {
        '<leader>gs',
        function()
          require('telescope.builtin').git_status()
        end,
        desc = '[G]it [S]tatus',
      },
      {
        '<leader>gc',
        function()
          require('telescope.builtin').git_bcommits { prompt_title = '[G]it Buffer [c]ommits' }
        end,
        desc = '[G]it [B]uffer [c]ommits',
      },
      {
        '<leader>gC',
        function()
          require('telescope.builtin').git_commits { prompt_title = '[G]it Directory [C]ommits' }
        end,
        desc = '[G]it Directory [C]ommits',
      },
      -- Y-prefix (muscle memory)
      {
        '<leader>yg',
        function()
          require('telescope.builtin').live_grep()
        end,
        desc = '[S]earch by [G]rep',
      },
      {
        '<leader>yh',
        function()
          require('telescope.builtin').command_history()
        end,
        desc = '[S]earch [C]command [H]istory',
      },
      {
        '<leader>yo',
        function()
          require('telescope.builtin').lsp_document_symbols()
        end,
        desc = '[Y]o [O]utline (lsp_document_symbols)',
      },
      { '<leader>ys', ':Telescope find_files hidden=true no_ignore=true search_dirs=~', desc = '[Y]o [S]earch search_dirs=~' },
      -- Alt/Ctrl shortcuts
      {
        --- Find files including hidden and ignored, but exclude noisy directories.
        --- Uses fd --exclude for fast pre-filtering at traversal level (skips dirs entirely).
        '<A-p>',
        function()
          require('telescope.builtin').find_files {
            results_title = 'Find Files (hidden, no_ignore)',
            prompt_title = '[F]ind [F]iles (hidden, no_ignore, [no vendor,node_modules,.git])',
            find_command = {
              'fd',
              '--type',
              'f',
              '--hidden',
              '--no-ignore',
              '--follow',
              '--exclude',
              'vendor',
              '--exclude',
              'node_modules',
              '--exclude',
              '.git',
            },
          }
        end,
        desc = 'Find Files (hidden, no_ignore)',
      },
      {
        '<C-p>',
        function()
          local actions = require 'telescope.actions'
          local open
          open = function(hidden)
            require('telescope.builtin').find_files {
              follow = true,
              hidden = hidden,
              prompt_title = ('Find Files (Fuzzy)  [%s]'):format(hidden and 'hidden:on' or 'hidden:off'),
              attach_mappings = function(_, map)
                map({ 'i', 'n' }, '<C-h>', function(prompt_bufnr)
                  actions.close(prompt_bufnr)
                  open(not hidden)
                end)
                return true
              end,
            }
          end
          open(false) -- start with dotfiles hidden; <C-h> toggles them on/off
        end,
        desc = '[S]earch [F]iles (Fuzzy) (<C-p> or <leader>sf; <C-h> toggles hidden)',
      },
      -- Buffer fuzzy find
      {
        '<leader>//',
        function()
          require('telescope.builtin').current_buffer_fuzzy_find { prompt_title = 'Current Buffer Fuzzy', results_title = 'Results Buffer Fuzzy' }
        end,
        desc = '[/]/ current_buffer_fuzzy_find',
      },
    },
    config = function()
      local action_layout = require 'telescope.actions.layout'
      local action_state = require 'telescope.actions.state'

      -- Persist layout preference across sessions
      local layout_file = vim.fn.stdpath 'data' .. '/telescope_layout.txt'
      local function get_saved_layout()
        local f = io.open(layout_file, 'r')
        if f then
          local layout = f:read '*l'
          f:close()
          if layout and layout ~= '' then
            return layout
          end
        end
        return 'flex'
      end

      local function save_layout(layout)
        local f = io.open(layout_file, 'w')
        if f then
          f:write(layout)
          f:close()
        end
      end

      local function cycle_layout_and_save(prompt_bufnr)
        action_layout.cycle_layout_next(prompt_bufnr)
        local picker = action_state.get_current_picker(prompt_bufnr)
        if picker and picker.layout_strategy then
          require('telescope.config').values.layout_strategy = picker.layout_strategy
          save_layout(picker.layout_strategy)
        end
      end

      require('telescope').setup {
        defaults = {
          file_ignore_patterns = { 'node_modules', '.git/', 'dist/', 'build/', '_ide_helper_models.php' },
          layout_strategy = get_saved_layout(),
          layout_config = {
            flex = { flip_columns = 100 },
            horizontal = { preview_width = 0.5 },
            vertical = { preview_height = 0.4 },
          },
          cycle_layout_list = { 'flex', 'vertical', 'horizontal' },
          mappings = {
            i = {
              ['<M-p>'] = { action_layout.toggle_preview, type = 'action', opts = { desc = 'Toggle preview' } },
              ['<M-l>'] = { cycle_layout_and_save, type = 'action', opts = { desc = 'Cycle layout (saves)' } },
            },
            n = {
              ['<M-p>'] = { action_layout.toggle_preview, type = 'action', opts = { desc = 'Toggle preview' } },
              ['<M-l>'] = { cycle_layout_and_save, type = 'action', opts = { desc = 'Cycle layout (saves)' } },
            },
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
      pcall(require('telescope').load_extension, 'live_grep_args')
      pcall(require('telescope').load_extension, 'media_files')
    end,
  },

  -- LSP Plugins
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        -- { path = 'luvit-meta/library', words = { 'vim%.uv' } },
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    event = 'BufReadPost',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`

      -- { 'mason-org/mason.nvim', opts = {}, config = true }, -- NOTE: Must be loaded before dependants
      { 'mason-org/mason.nvim', opts = { firewall = { enabled = true } } }, -- NOTE: Must be loaded before dependants
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      -- Brief aside: **What is LSP?**
      --
      -- LSP is an initialism you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
      -- and elegantly composed help section, `:help lsp-vs-treesitter`

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          --[[ local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end ]]
          -- NB: map() modified here to accept opts or {} so I can add silent = false.
          local map = function(keys, func, desc, mode, opts)
            mode = mode or 'n'
            opts = vim.tbl_extend('force', { buffer = event.buf, desc = 'LSP: ' .. desc }, opts or {})
            vim.keymap.set(mode, keys, func, opts)
          end
          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          -- map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          -- This is defined in snacks.lua so I can remark it.
          --[[ map('gd', function()
            -- Is this different from C-]?
            Snacks.picker.lsp_definitions()
          end, '[G]oto [D]efinition (Snacks.picker.lsp_definitions()', nil, { silent = false }) ]]
          -- map('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
          -- map('gV', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition', { 'v' })
          -- map('gV', '<cmd>vertical wincmd ]<cr>', '[G]oto Definition [V]ertical Split')
          map('gV', '<cmd>vertical wincmd ] | normal! zz<cr>', '[G]oto Definition [V]ertical Split')

          -- Find references for the word under your cursor.
          -- Uses grr to align with Neovim 0.11 built-in gr* prefix convention
          -- (grn = rename, gra = code action are now Neovim 0.11 built-ins)
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          -- map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          -- map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
          map('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          --  Includes vendor/. The vendor-free version is the global <leader>sW; don't remap it here,
          --  a buffer-local map would shadow it.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols (incl. vendor)')

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          --    See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          -- The following code creates a keymap to toggle inlay hints in your
          -- code, if the language server you are using supports them
          --
          -- This may be unwanted, since they displace some of your code
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Diagnostic Config
      -- See :help vim.diagnostic.Opts
      vim.diagnostic.config {
        severity_sort = true,
        source = true,
        float = { border = 'rounded', source = 'if_many' },
        virtual_lines = false,
        -- jump = { float = true }, -- auto-open float when jumping with [d / ]d
        -- jump = { on_jump = true }, -- see on_jump field. Commenting out will be default.
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = {
          source = 'if_many',
          -- source = true,
          spacing = 2,
          format = function(diagnostic)
            local diagnostic_message = {
              [vim.diagnostic.severity.ERROR] = diagnostic.message,
              [vim.diagnostic.severity.WARN] = diagnostic.message,
              [vim.diagnostic.severity.INFO] = diagnostic.message,
              [vim.diagnostic.severity.HINT] = diagnostic.message,
            }
            return diagnostic_message[diagnostic.severity]
          end,
        },
      }

      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP specification.
      --  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      --
      local servers = {
        clangd = {},
        -- gopls = {},
        pyright = {},
        marksman = {
          -- Use .marksman.toml as workspace root (not cwd or .git)
          root_dir = require('lspconfig.util').root_pattern '.marksman.toml',
        },
        -- rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`tsserver`) will work just fine
        -- tsserver = {},
        -- intelephense = {}
        html = {},
        jsonls = {
          on_new_config = function(new_config)
            new_config.settings = vim.tbl_deep_extend('force', new_config.settings or {}, {
              json = {
                schemas = require('schemastore').json.schemas(),
                validate = { enable = true },
              },
            })
          end,
        },
        -- ts_Ls = {}

        lua_ls = { -- {{{
          -- cmd = {...},
          -- filetypes = { ...},
          -- capabilities = {},
          settings = {
            Lua = {
              --[[ diagnostics {
                globals = { 'vim', 'Snacks' },
              } , ]]
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        }, -- }}}
        -- vue_ls = {},
        ansiblels = {},
        systemd_lsp = {}, -- JFryy/systemd-lsp (Rust): unit files, ft=systemd
        yamlls = {
          settings = {
            yaml = {
              schemaStore = { enable = true }, -- Auto-fetch from schemastore.org
              schemas = {
                -- Custom schemas (global location)
                ['/home/bernie/.local/share/schemas/homestead-schema.json'] = '**/Homestead.yaml',
              },
            },
          },
        },
      }

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu.
      -- require('mason').setup()

      -- Mason uses its own package names (hyphenated), not LSP config names.
      -- Since we removed mason-lspconfig (the name-translation layer), list Mason names explicitly.
      local ensure_installed = {
        -- LSP servers (Mason package names)
        'ansible-language-server',
        'bash-language-server',
        'clangd',
        'html-lsp',
        'json-lsp',
        'lua-language-server',
        'marksman',
        'pyright',
        'systemd-lsp',
        'yaml-language-server',
        -- Formatters & linters
        'stylua',
        -- Python. conform runs `python = { 'isort', 'black' }` and nvim-lint
        -- runs `python = { 'ruff' }`, but none of the three were pinned here,
        -- so isort and ruff were simply absent (black happened to exist at
        -- /usr/bin/black, from the system, not from this config). Listing them
        -- is what makes the Python setup reproducible on a fresh machine.
        'isort',
        'ruff',
      }
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Configure and enable each LSP server directly (Neovim 0.11+ native API)
      for name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },
  -- LInter ?
  {
    'mfussenegger/nvim-lint',
    event = 'BufReadPost',
    config = function()
      require('lint').linters_by_ft = {
        html = { 'htmlhint' },
        yaml = { 'yamllint' },
      }
      vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, {
        callback = function()
          require('lint').try_lint()
        end,
      })
    end,
  },
  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>yf',
        --'<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback', lsp_fallback = true, timeout_ms = 2000 }
        end,
        mode = '',
        desc = '[F]ormat buffer (conform)',
      },
    },
    opts = {
      notify_on_error = false,
      -- format_on_save = function(bufnr) -- the original function, but format_on_save suggested instead
      format_after_save = function(bufnr)
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        -- I don't want to save on php because I will lose easy Git blame
        -- results on all files. Otherwise I would.
        -- FIXME Disable this only on the loanconnect project.
        local disable_filetypes = { c = true, cpp = true, php = true, javascript = true }
        local lsp_format_opt
        if disable_filetypes[vim.bo[bufnr].filetype] then
          lsp_format_opt = 'never'
        else
          lsp_format_opt = 'fallback'
        end
        return {
          -- timeout_ms = 500,
          timeout_ms = 2500,
          lsp_format = lsp_format_opt,
          --  Error  02:00:54 PM notify.error Conform format_on_save cannot use async=true. Use format_after_save instead.
        }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        -- Conform can also run multiple formatters sequentially
        python = { 'isort', 'black' },
        --
        -- You can use 'stop_after_first' to run the first available formatter from the list
        -- javascript = { 'prettierd', 'prettier', stop_after_first = true },
        javascript = { 'prettierd', stop_after_first = true },
        -- I added below then removed as did not seem to help
        --php = { 'pint', 'php-cs-fixer', stop_after_first = false },
        --php = { 'pint', 'php-cs-fixer', 'phpcbf', stop_after_first = false },
        --php = { 'php-cs-fixer', 'pint', 'phpcbf', stop_after_first = true },
        -- php = { 'php-cs-fixer', 'phpcbf', stop_after_first = true, timeout_ms = 500 },
        -- php = { 'php-cs-fixer', stop_after_first = true, timeout_ms = 500 },
        blade = { 'blade-formatter' },
        markdown = { 'cbfmt', 'markdown-toc', 'markdownlint', stop_after_first = false },
        -- sql = { 'sqlfmt', 'sqruff' },
        sql = { 'sql_formatter', 'sqlfluff', stop_after_first = true },
        -- php = { 'pretty-php', 'duster', 'php-cs-fixer' },
        -- php = { 'duster', 'php-cs-fixer' },
        -- php = { 'php-cs-fixer', 'prettierd' },
        php = { 'php-cs-fixer' },
        html = { 'prettierd', 'htmlhint' },
        sh = { 'shfmt' },
        caddy = { 'caddy' },

        -- yaml = { 'ymlfmt', stop_after_first = false },
      },
      formatters = {
        shfmt = {
          prepend_args = { '-i', '4' }, -- 4 spaces for indentation
        },
        sqlfluff = {
          require_cwd = false,
        },
        ['php-cs-fixer'] = {
          command = 'php-cs-fixer',
          args = {
            'fix',
            '--rules=@PSR12', -- other presets available
            '$FILENAME',
          },
          stdin = false,
        },
      },
    },
  },

  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'InsertEnter',
    version = '1.*',
    dependencies = {
      -- Snippet Engine
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` contains a variety of premade snippets.
          --    See the README about individual language/framework/plugin snippets:
          --    https://github.com/rafamadriz/friendly-snippets
          -- {
          --   'rafamadriz/friendly-snippets',
          --   config = function()
          --     require('luasnip.loaders.from_vscode').lazy_load()
          --   end,
          -- },
          'saghen/blink.compat',
          'moyiz/blink-emoji.nvim', -- native blink.cmp emoji source
        },
        opts = {},
      },
      'folke/lazydev.nvim',
      { 'giuxtaposition/blink-cmp-copilot', enabled = true },
      {
        'bydlw98/blink-cmp-sshconfig',
        -- requires: +sudo snap install astral-uv --classic
        build = 'make',
      },
      {
        'rafamadriz/friendly-snippets',
        config = function()
          require('luasnip.loaders.from_vscode').lazy_load()
          require('luasnip.loaders.from_lua').lazy_load { paths = { vim.fn.stdpath 'config' .. '/luasnippets' } }
        end,
      },
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- 'default' (recommended) for mappings similar to built-in completions
        --   <c-y> to accept ([y]es) the completion.
        --    This will auto-import if your LSP supports it.
        --    This will expand snippets if the LSP sent a snippet.
        -- 'super-tab' for tab to accept
        -- 'enter' for enter to accept
        -- 'none' for no mappings
        --
        -- For an understanding of why the 'default' preset is recommended,
        -- you will need to read `:help ins-completion`
        --
        -- No, but seriously. Please read `:help ins-completion`, it is really good!
        --
        -- All presets have the following mappings:
        -- <tab>/<s-tab>: move to right/left of your snippet expansion
        -- <c-space>: Open menu or open docs if already open
        -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
        -- <c-e>: Hide menu
        -- <c-k>: Toggle signature help
        --
        -- See :h blink-cmp-config-keymap for defining your own keymap
        preset = 'default',
        -- Free insert-mode <c-k> for native digraphs (:h i_CTRL-K); signature
        -- toggle moves to <c-s>, matching Neovim's built-in i_CTRL-S.
        ['<C-k>'] = false,
        ['<C-s>'] = { 'show_signature', 'hide_signature', 'fallback' },

        -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
        --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
      },

      appearance = {
        -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',
      },

      completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        -- Optionally, set `auto_show = true` to show the documentation after a delay.
        documentation = { auto_show = true, auto_show_delay_ms = 500 },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev', 'buffer', 'copilot', 'sshconfig', 'emoji' },
        per_filetype = {
          lua = { inherit_defaults = true, 'lazydev' },
          -- vim-dadbod-completion: the `dadbod` provider is defined below, but
          -- blink only queries providers listed here (or in `default`). Activate
          -- it for SQL buffers so table/column/keyword completion works.
          sql = { inherit_defaults = true, 'dadbod' },
          mysql = { inherit_defaults = true, 'dadbod' },
          plsql = { inherit_defaults = true, 'dadbod' },
        },
        providers = {
          lazydev = {
            name = 'LazyDev',
            module = 'lazydev.integrations.blink',
            score_offset = 100, -- show at a higher priority than lsp
          },
          copilot = {
            name = 'copilot',
            module = 'blink-cmp-copilot',
            score_offset = 50,
            async = true,
          },
          sshconfig = {
            name = 'SshConfig',
            module = 'blink-cmp-sshconfig',
          },
          laravel = {
            name = 'laravel',
            module = 'blink.compat.source',
            score_offset = 95, -- show at a higher priority than lsp
          },
          emoji = {
            module = 'blink-emoji',
            name = 'Emoji',
            score_offset = 15,
            min_keyword_length = 2,
            opts = { insert = true }, -- insert emoji (not :name:)
          },
          dadbod = { name = 'Dadbod', module = 'vim_dadbod_completion.blink' },
        },
      },

      snippets = { preset = 'luasnip' },

      -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
      -- which automatically downloads a prebuilt binary when enabled.
      --
      -- By default, we use the Lua implementation instead, but you may enable
      -- the rust implementation via `'prefer_rust_with_warning'`
      --
      -- See :h blink-cmp-config-fuzzy for more information
      -- fuzzy = { implementation = 'lua' },
      fuzzy = { implementation = 'prefer_rust_with_warning' },

      -- Shows a signature help window while you type arguments for a function
      signature = { enabled = true },
    },
    opts_extend = { 'sources.default' },
  },

  { -- You can easily change to a different colorscheme.
    -- Change the name of the colorscheme plugin below, and then
    -- change the command in the config to whatever the name of that colorscheme is.
    --
    -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
    'folke/tokyonight.nvim',
    -- 'ellisonleao/gruvbox.nvim',
    -- 'craftzdog/solarized-osaka',
    -- 'lifepillar/vim-gruvbox8',
    lazy = false,
    priority = 1000, -- Make sure to load this before all the other start plugins.
    init = function()
      -- Load the colorscheme here.
      -- Like many other themes, this one has different styles, and you could load
      -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
      -- vim.cmd.colorscheme 'tokyonight-night'
      --vim.cmd.colorscheme 'tokyonight-storm'
      -- We will keep any tokyo* because of neo-tree working best with it
      -- https://github.com/LazyVim/LazyVim/issues/2527
      --vim.cmd.colorscheme 'tokyonight'
      vim.cmd.colorscheme 'tokyonight-night'
      -- vim.cmd.colorschem 'github_dark_default'
      -- vim.cmd.colorscheme 'solarized-osaka-storm'
      --vim.cmd.colorscheme 'catppuccin-frappe'
      --vim.cmd.colorscheme 'github-dark-tritanopia'
      --vim.cmd.colorscheme 'gruvbox8'

      -- You can configure highlights by doing something like:
      vim.cmd.hi 'Comment gui=none'
    end,
  },
  -- Highlight todo, notes, etc in comments (configured in lua/custom/plugins/todo-comments.lua)
  {
    'nvim-lualine/lualine.nvim',
    -- lazy = false,
    event = 'VeryLazy',
    -- dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = function()
      -- Custom component to show git revision and date for fugitive buffers
      local fugitive_cache = {}
      local function fugitive_rev()
        local bufname = vim.fn.expand '%'
        if bufname:match '^fugitive://' then
          -- Check cache first
          if fugitive_cache[bufname] then
            return fugitive_cache[bufname]
          end
          -- Extract the commit hash from fugitive:// path
          local rev = bufname:match '%.git//(%x+)'
          if rev then
            -- Get commit date and timestamp
            local git_out = vim.fn.system('git log -1 --format=%ci,%ct ' .. rev .. ' 2>/dev/null')
            local date, timestamp = git_out:match '^(%d+%-%d+%-%d+).-,(%d+)'
            local result
            if date and timestamp then
              local days_ago = math.floor((os.time() - tonumber(timestamp)) / 86400)
              local ago_str
              if days_ago == 0 then
                ago_str = 'today'
              elseif days_ago == 1 then
                ago_str = '1d'
              elseif days_ago < 30 then
                ago_str = days_ago .. 'd'
              elseif days_ago < 365 then
                ago_str = math.floor(days_ago / 30) .. 'mo'
              else
                ago_str = math.floor(days_ago / 365) .. 'y'
              end
              result = ' ' .. rev:sub(1, 7) .. ' ' .. date .. ' (' .. ago_str .. ')'
            else
              result = ' ' .. rev:sub(1, 7)
            end
            fugitive_cache[bufname] = result
            return result
          end
          return ' GIT'
        end
        return ''
      end

      return {
        options = {
          theme = 'auto',
          disabled_filetypes = {
            statusline = { 'qf' },
          },
        },
        sections = {
          lualine_a = {
            {
              function()
                local prose = require('custom.prose').mode_label()
                if prose then
                  return prose
                end
                return require('lualine.utils.mode').get_mode()
              end,
            },
          },
          -- lualine_b = { 'branch', 'diff', 'diagnostics', { max_length = 20 } },
          -- lualine_b = { 'branch', 'diagnostics', { max_length = 20 } },
          -- Filename lives in section b (with branch), which lualine never
          -- truncates — Vim's `%<` truncation marker is placed at the start of
          -- section c. shorting_target abbreviates the dir parts (keeping the
          -- basename) if b itself gets tight, so the filename is always visible.
          lualine_b = {
            'branch',
            { 'filename', path = 1, shorting_target = 40 },
            { fugitive_rev, color = { fg = '#fabd2f', gui = 'bold' } },
          },
          -- lualine_b = {'branch', 'diff', 'diagnostics'},
          -- Aerial breadcrumb owns section c. Because `%<` sits at the start of
          -- c, Vim left-trims the breadcrumb when the line overflows — dropping
          -- the top levels and KEEPING the current/deepest section. It shows the
          -- full path whenever there's room. No fmt: the component embeds
          -- highlight codes, so string-slicing it would corrupt the output.
          lualine_c = {
            { 'aerial', dense = true, dense_sep = '.' },
          },
          lualine_x = {
            'filetype',
          },
          lualine_y = {
            'progress',
            {
              function()
                return vim.wo.wrap and '↵' or ''
              end,
              color = function()
                if vim.wo.wrap then
                  return { fg = '#fe8019', gui = 'bold' }
                end
              end,
              padding = { left = 1, right = 1 },
            },
          },
          lualine_z = { 'location', 'selectioncount', 'searchcount' },
        },
        inactive_sections = {
          lualine_b = { { fugitive_rev, color = { fg = '#fabd2f' } } },
          lualine_c = { 'filename' },
        },
      }
    end,
  },
  { -- Collection of various small independent plugins/modules
    'nvim-mini/mini.nvim',
    event = 'VimEnter',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup { n_lines = 500 }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      -- Enabled - now leap/sneak uses 'gs'
      require('mini.surround').setup()

      -- require('mini.starter').setup()

      -- Simple and easy statusline.
      --  You could remove this setup call if you don't like it,
      --  and try some other statusline plugin
      local statusline = require 'mini.statusline'
      -- set use_icons to true if you have a Nerd Font
      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- Defer non-critical mini modules to VeryLazy for faster startup
      vim.api.nvim_create_autocmd('User', {
        pattern = 'VeryLazy',
        callback = function()
          require('mini.align').setup()

          --*mini.files* Navigate and manipulate file system
          -- require('mini.files').setup()

          -- Adds some cool stuff in addition to fugitive.
          -- require('mini.git').setup()

          -- require('mini.diff').setup()

          require('mini.sessions').setup {
            autoread = false,
            autowrite = false,
            directory = '',
            file = 'Session.vim',
            verbose = { read = true, write = true, delete = true },
          }

          local map = require 'mini.map'
          map.setup {
            integrations = {
              map.gen_integration.builtin_search(),
              map.gen_integration.diagnostic {
                error = 'DiagnosticFloatingError',
                warn = 'DiagnosticFloatingWarn',
              },
              map.gen_integration.gitsigns(),
            },
            symbols = {
              encode = map.gen_encode_symbols.dot '4x2',
              scroll_line = '█',
              scroll_view = '┃',
            },
            window = { width = 8, winblend = 25 },
          }

          -- require('mini.splitjoin').setup()

          require('mini.jump').setup()

          require('mini.animate').setup {
            resize = { enable = false },
            -- Cursor animation is handled by smear-cursor.nvim (the trailing
            -- "smear" effect). Disable it here so the cursor isn't animated
            -- twice on every CursorMoved. mini.animate still owns scroll /
            -- open / close. See lua/custom/plugins/smear-cursor.lua.
            cursor = { enable = false },
          }

          require('mini.bufremove').setup()

          require('mini.hipatterns').setup()
          -- require('mini.visits').setup()

          -- ... and there is more!
          --  Check out: https://github.com/echasnovski/mini.nvim
          require('mini.extra').setup()
        end,
      })
    end,
  },
  { -- Highlight, edit, and navigate code (main branch — Nvim 0.12+)
    -- Migrated 2026-05-25: master archived, opts-based module system removed.
    -- highlight/indent/folds are no longer opt switches — enabled via FileType autocmd below.
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    opts = {
      ensure_installed = {
        'bash',
        'c',
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'php',
        'python',
        'javascript',
        'vue',
        'scss',
        'sql',
        'svelte',
        'toml',
        'tsx',
        'typst',
        'xml',
        'yaml',
        'ini',
        'bruno',
        'caddy',
      },
    },
    config = function(_, opts)
      -- Register bruno parser (not in upstream nvim-treesitter registry).
      -- Uses the already-downloaded lazy plugin dir so nothing extra is downloaded.
      -- Must re-register in TSUpdate because reload_parsers() wipes the table.
      local function register_bruno()
        require('nvim-treesitter.parsers').bruno = {
          install_info = {
            path = vim.fn.stdpath 'data' .. '/lazy/tree-sitter-bruno',
            files = { 'src/parser.c', 'src/scanner.c' },
            queries = 'queries',
          },
          filetype = 'bruno',
        }
      end
      register_bruno()
      vim.api.nvim_create_autocmd('User', { pattern = 'TSUpdate', callback = register_bruno })

      local TS = require 'nvim-treesitter'

      -- Initialize the plugin: registers :TSInstall/:TSUpdate commands, wires up
      -- install_dir → runtimepath, and registers parser/query discovery.
      -- Without this, install() runs async but produces no files; commands don't exist.
      TS.setup(opts)

      -- Install any missing parsers (main-branch API; no auto_install on opts anymore)
      if TS.get_installed then
        local installed = {}
        for _, p in ipairs(TS.get_installed 'parsers' or {}) do
          installed[p] = true
        end
        local to_install = {}
        for _, p in ipairs(opts.ensure_installed) do
          if not installed[p] then
            table.insert(to_install, p)
          end
        end
        if #to_install > 0 then
          TS.install(to_install)
        end
      end

      -- Filetypes where we explicitly want vim's regex highlighter, not treesitter
      -- (was `additional_vim_regex_highlighting = { 'ruby' }` on master)
      local skip_treesitter = { ruby = true }

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('bernie_treesitter', { clear = true }),
        callback = function(ev)
          local ft = ev.match
          if skip_treesitter[ft] then
            return
          end
          local lang = vim.treesitter.language.get_lang(ft)
          if lang and pcall(vim.treesitter.start, ev.buf, lang) then
            -- Folds (window-local — must use vim.wo, not vim.bo)
            if vim.treesitter.query.get(lang, 'folds') then
              vim.wo.foldmethod = 'expr'
              vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            end

            -- Indent (buffer-local)
            if vim.treesitter.query.get(lang, 'indents') then
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end
          -- vim regex highlighter: supplement when TS is active, sole highlighter when no parser
          vim.bo[ev.buf].syntax = 'ON'
        end,
      })
    end,
  },
  --[[ {
    'SergioRibera/cmp-dotenv',
    sources = {
      {
        name = 'dotenv',
        option = {
          eval_on_confirm = flase,
          show_content_on_docs = true,
        },
      },
    },
  }, ]]

  -- The following two comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  require 'kickstart.plugins.debug',
  require 'kickstart.plugins.indent_line',
  require 'kickstart.plugins.lint',
  require 'kickstart.plugins.autopairs',
  -- require 'kickstart.plugins.neo-tree', -- Adding myself. See lua/custom/plugins/neo-tree.lua for configuration
  require 'kickstart.plugins.gitsigns', -- adds gitsigns recommend keymaps

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  --    For additional information, see `:help lazy.nvim-lazy.nvim-structuring-your-plugins`
  { import = 'custom.plugins' },
}

-- Define the PHP debug configuration
-- This tells nvim-dap how to connect to Xdebug
-- require('dap.configurations.php').php = {
--[[ require('dap.configurations.php').php = {
  {
    type = 'php',
    request = 'launch',
    name = 'Listen for Xdebug',
    port = 9003, -- Default Xdebug 3 port
    host = '192.168.10.10',
    address = 'http://192.168.10.10',
    hostName = 'http://192.168.10.10',
    -- Optional: Add path mappings if your project root on your host machine
    -- is different from the path inside a Docker container or remote server
    -- pathMappings = {
    --   ["/var/www/html"] = "${workspaceFolder}",
    -- },
  },
} ]]
--[[ dap.configurations.php = {
  {
    name = 'Listen for Xdebug',
    type = 'php',
    request = 'launch',
    port = 9003, -- Match this port to your xdebug.client_port setting in php.ini
  }, ]]
-- You can add other configurations here, e.g., for CLI scripts
--[[ {
    name = 'Launch currently open script',
    type = 'php',
    request = 'launch',
    port = 9003,
    program = '${file}',
    host = '192.168.10.10',
    address = 'http://192.168.10.10',
    hostName = 'http://192.168.10.10',
  },
} ]]
-- NOTE: Now I put them in after/plugin/keymaps.lua
-- Keep my keymaps here to keep init.lua smaller.
-- require 'lua.custom.keymaps.keymaps'
--
-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et fdm=marker fmr={{{,}}}
