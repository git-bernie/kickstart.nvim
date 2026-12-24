-- Security findings and decisions from inside Neovim: lua/custom/registers.lua
local function registers()
  return require 'custom.registers'
end

vim.api.nvim_create_user_command('Sr', function(o)
  registers().command('S', o.fargs)
end, { nargs = '*', desc = 'Security register: go to a finding or list them' })

vim.api.nvim_create_user_command('Dq', function(o)
  registers().command('D', o.fargs, o.bang)
end, { nargs = '*', bang = true, desc = 'Decisions queue: go to a decision or list them (! = personal)' })

vim.keymap.set('n', '<leader>sS', '<cmd>Sr<CR>', { desc = '[S]earch [S]ecurity findings' })
vim.keymap.set('n', '<leader>sq', '<cmd>Dq<CR>', { desc = '[S]earch decisions [q]ueue' })
vim.keymap.set('n', '<leader>sj', function()
  registers().go_to_cursor()
end, { desc = '[S]earch: [j]ump to the S or D number under the cursor' })
