-- ecolog2.nvim: LSP client for the `ecolog-lsp` binary (successor to ecolog.nvim's beta branch).
-- Completion arrives via LSP, so blink.cmp's built-in `lsp` source picks it up; no blink source needed.
-- Binary lookup order: Mason -> PATH -> ~/.cargo/bin.
return {
  'ph1losof/ecolog2.nvim',
  lazy = false,
  build = 'cargo install ecolog-lsp',
  keys = {
    { '<leader>sv', '<cmd>Ecolog list<cr>', desc = '[S]earch en[v] variables' },
    { '<leader>sV', '<cmd>Ecolog files select<cr>', desc = '[S]elect active .en[V] file(s)' },
  },
  init = function()
    -- ecolog-lsp takes seconds to answer workspace/symbol for short queries, and the symbol picker
    -- waits for every client on each keystroke. ecolog has no setting for this, so stop advertising it.
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('ecolog-no-workspace-symbols', { clear = true }),
      callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.name == 'ecolog' then
          client.server_capabilities.workspaceSymbolProvider = false
        end
      end,
    })
  end,
  opts = {
    lsp = {
      -- Off: in Laravel it flags env() default args ('mysql') and config() keys as undefined vars.
      features = { diagnostics = false },
    },
  },
}
