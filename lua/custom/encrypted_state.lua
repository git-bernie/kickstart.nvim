-- Keep undo and backup files for anything under /data (the encrypted
-- partition) on /data too, and all swap files. Otherwise editing a secret
-- there leaves readable copies in ~/.undodir, ~/.backupdir and the swap folder
-- on the plain disk.
--
-- undodir and backupdir are global options, so they can't be set per buffer.
-- Instead they are switched just before Neovim uses them: on read (undo is
-- loaded) and on write (backup and undo are saved). Paths are resolved first,
-- so ~/.env -> /data/secrets/env counts as /data.
--
-- Swap can't be switched that way: Neovim creates it before BufReadPre. So
-- every swap file goes to /data, and to the old folder if /data isn't mounted.
local M = {}

local ROOT = '/data/'
local STATE = '/data/nvim'

local function make_dirs()
  for _, dir in ipairs { 'undo', 'backup', 'swap' } do
    vim.fn.mkdir(STATE .. '/' .. dir, 'p', tonumber('700', 8))
  end
end

function M.setup()
  -- Trailing // puts the full path in the file name, as in the plain folders.
  local plain = { undodir = vim.o.undodir, backupdir = vim.o.backupdir }
  local encrypted = { undodir = STATE .. '/undo//', backupdir = STATE .. '/backup//' }

  -- Only when /data is mounted (a different device from /), so the folders are
  -- never created on the plain disk underneath the mount point.
  local data, slash = vim.uv.fs_stat '/data', vim.uv.fs_stat '/'
  if data and slash and data.dev ~= slash.dev then
    make_dirs()
  end
  vim.o.directory = STATE .. '/swap//,' .. vim.o.directory

  vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile', 'BufEnter', 'BufFilePost', 'BufWritePre', 'FileWritePre', 'FileAppendPre' }, {
    group = vim.api.nvim_create_augroup('encrypted_state', { clear = true }),
    callback = function(ev)
      local path = vim.fn.resolve(vim.fn.fnamemodify(ev.match, ':p'))
      local dirs = vim.startswith(path, ROOT) and encrypted or plain
      for option, value in pairs(dirs) do
        vim.o[option] = value
      end
    end,
  })
end

return M
