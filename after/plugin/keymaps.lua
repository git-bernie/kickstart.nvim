--[ Bernie's Keymaps ]]
-- vim: set fdm=marker:
-- htps://www.reddit.com/r/neovim/comments/15ey6iu/any_reason_vimkeymapset_will_not_work_in/
-- print 'Loading after/keymap/keymaps.lua'

-- vim.keymap.set('n', '<Space>xyy', ':lua print("Hello, world!")<CR>', { desc = 'Print "Hello, world!' })
-- cabbrev evv e ~/.vimrc

-- Override the default C-] with LSP definition, but preserve tag jump in help buffers
vim.keymap.set('n', '<C-]>', function()
  if vim.bo.filetype == 'help' then
    vim.cmd('tag ' .. vim.fn.expand '<cword>')
  else
    vim.lsp.buf.definition()
    vim.cmd 'normal! zz'
  end
end, { noremap = true, silent = true })

-- the | normal! zi will toggle the folding in the diff view
vim.keymap.set('n', '<Space>gv', '<cmd>Gvdiffsplit | normal! zi<CR>', { desc = '[G][V]diffsplit Open a vertical diffsplit' })
vim.keymap.set('n', '<Space>cd', '<cmd>cd %:p:h<CR>', { desc = '[C]hange [D]irectory to the current file' })
vim.keymap.set('n', '<Space>lcd', '<cmd>lcd %:p:h<CR>', { desc = '[L]ocal [C]hange [D]irectory to the current file' })
-- Open the Working-With-Claude collaboration guidelines
vim.keymap.set('n', '<leader>??', '<cmd>edit ~/.claude/playbook/best-practices/working-with-claude.md<CR>', { desc = 'Open Working-With-Claude guidelines' })
--- Let me have "oo" and "OO" do what I want
-- Problem: oo and OO slow down "o" and "O" so find a better mapping
-- map ]<Space> o<esc>
-- map ]<Space> o<esc>
--  [[ Normal mode mappings]]
vim.keymap.set('n', '[<Leader>', 'O<esc>', { desc = 'Add a line above and return to normal mode' })
vim.keymap.set('n', ']<Leader>', 'o<esc>', { desc = 'Add a line below and return to normal mode' })
-- vim.keymap.set('v', '<Leader>1f', vim.lsp.buf.format, { desc = '[1] visual line [F]ormat' })
vim.keymap.set('c', '<c-a>', '<home>', { silent = false })
vim.keymap.set('c', '<c-b>', '<left>', { silent = false })
vim.keymap.set('c', '<c-e>', '<end>', { silent = false })
vim.keymap.set('c', '<c-h>', '<backspace>', { silent = false })
-- c-d usually does something else less necessary? tab handles old c-d
vim.keymap.set('c', '<c-d>', '<delete>', { silent = false, desc = 'delete in the commandline' })
--  telescope.command_history() will do this now
vim.keymap.set('c', '<c-f>', '<right>', { silent = false })

-- insert mode
vim.keymap.set('i', '<c-f>', '<right>', { silent = false })
vim.keymap.set('i', '<c-b>', '<left>', { silent = false })
vim.keymap.set('i', '<c-d>', '<delete>', { silent = false })
vim.keymap.set('i', '<c-h>', '<backspace>', { silent = false })
vim.keymap.set('i', '<c-a>', '<home>', { silent = false })
vim.keymap.set('i', '<c-e>', '<end>', { silent = false })

vim.keymap.set('n', ']j', '<cmd>cnext<cr>', { desc = ':cnext' })
vim.keymap.set('n', '[j', '<cmd>cprevious<cr>', { desc = ':cprevious' })
vim.keymap.set('n', '<a-j>', '<cmd>cnext<cr>', { desc = ':cnext' })
vim.keymap.set('n', '<a-k>', '<cmd>cprevious<cr>', { desc = ':cprevious' })
-- 's' causes lots of grief
-- vim.keymap.set('n', 's', '<cmd>WhichKey<cr>', { desc = '[s]how which key mappings for cmd mode' })
vim.keymap.set('n', '<Leader>wk', '<cmd>WhichKey<cr>', { desc = 'Sho[W] [W]hich key mappings for cmd mode' })
vim.keymap.set('i', 'jk', '<esc>', { desc = '[jk] to escape' })
-- never used
-- vim.keymap.set('i', 'jK', '<esc>:write<cr>', { desc = '[jK] to escape and save', silent = false })

--  [[ normal mode: ripgrep with args ]]
-- Filter syntax is `-g <glob>` or `-t<type>`, NOT `-- <glob>`. Telescope passes argv
-- straight to rg with no shell, so a glob is never expanded: after `--` rg reads
-- `*.php` as a literal *path*, which doesn't exist, and the search silently returns
-- nothing. `-- *.php` only appears to work in a terminal because bash expands it first.
vim.keymap.set('n', '<leader>sa', function()
  require('telescope').extensions.live_grep_args.live_grep_args { prompt_title = '[S]earch with rg [a]rgs ("word" -g *.php)' }
end, { desc = '[S]earch with rg [a]rgs (Telescope live_grep_args) "word" -g *.php' })

-- [[  commandline: ripgrep with args ]]
-- NOTE: every time I press rg quickly in command mode, this would trigger the command.
-- Not what I wanted.
--[[ vim.keymap.set(
  'c',
  'rg',
  ":lua require('telescope').extensions.live_grep_args.live_grep_args({prompt_title = '[R]ip[G]rep using live_grep_args (\"word\" -tphp)'})<cr>",
  {}
) ]]

vim.keymap.set('n', '<leader>tW', function()
  local set = vim.opt
  -- local diffoptstable = set.diffopt:get()
  local diffoptstable = set.diffopt:get()
  local __ = vim.fn.printf

  -- print('before ' .. vim.inspect(diffoptstable))
  ---@diagnostic disable-next-line: undefined-field
  -- if string.find(table, 'iwhiteall', 1, true) then
  local found_at = nil
  for i, value in ipairs(diffoptstable) do
    if value == 'iwhiteall' then
      -- print(__('%d found iwhiteall as a value', i))
      found_at = i
      break
      -- table.remove(diffoptstable, i)
    else
      -- print 'did not find iwhiteall as a value)'
      -- table.insert(diffoptstable, 'iwhiteall')
    end
  end

  -- print('found_at is now ' .. (found_at or 'nil'))

  if found_at == nil then
    -- add
    -- table.insert(diffoptstable, 'iwhiteall')
    -- table.insert(vim.opt.diffopt, 'iwhiteall')
    -- print 'Will try to insert iwhiteall...'
    -- table.insert(vim.opt.diffopt, 'iwhitInieall')
    vim.opt.diffopt:append 'iwhiteall'
  else
    -- print(__('Will try to remove whiteall from position #%s', tostring(found_at)))
    -- table.remove(vim.opt.diffopt, found_at)
    -- table.remove(vim.opt.diffopt, found_at)
    vim.opt.diffopt:remove 'iwhiteall'
  end
  -- print('afterwards: ' .. vim.inspect(vim.opt.diffopt:get()))
  print(vim.inspect(vim.opt.diffopt:get()))
end, { desc = '[T]oggle i[W]hiteall vim.opt.diffopt:append()/remove() iwhiteall' })

-- FIXME: set inv{option} to toggle instead?
vim.keymap.set('n', '<leader>tN', function()
  local set = vim.opt_local
  ---@diagnostic disable-next-line: undefined-field
  if set.number:get() and set.relativenumber:get() then
    set.relativenumber = false
    set.number = false
  else
    set.number = true
    set.relativenumber = true
  end
end, { desc = '[t]oggle [n]umber and relative number' })

vim.keymap.set('n', '<leader>tm', '<cmd>MarkdownPreviewToggle<CR>', { desc = '[T]oggle [m]arkdown preview', silent = false })
vim.keymap.set('n', '<leader>tM', '<cmd>Markview toggle<CR>', { desc = '[T]oggle [M]arkview (this buffer)' })
-- See nvim-treesitter-context
-- vim.keymap.set('n', '<leader>tx', '<cmd>TSContext toggle<CR>', { desc = '[T]oggle TSConte[x]t', silent = false })
--

-- See settings in init.lua for MiniSessions config
-- ms already taken by minimap
-- Use explicit cwd paths to ensure per-project sessions
vim.keymap.set('n', '<leader>mk', function()
  local session_path = vim.fn.getcwd() .. '/Session.vim'
  require('mini.sessions').write(session_path, { force = true })
end, { desc = '[M]a[k]e Session (cwd/Session.vim)', silent = false })

vim.keymap.set('n', '<leader>md', function()
  local session_path = vim.fn.getcwd() .. '/Session.vim'
  require('mini.sessions').delete(session_path, { force = true })
end, { desc = '[M]ake Session [D]elete (cwd/Session.vim)', silent = false })

vim.keymap.set('n', '<leader>mR', function()
  local session_path = vim.fn.getcwd() .. '/Session.vim'
  if vim.fn.filereadable(session_path) == 1 then
    require('mini.sessions').read(session_path, { force = true })
  else
    vim.notify('No Session.vim in ' .. vim.fn.getcwd(), vim.log.levels.WARN)
  end
end, { desc = '[M]iniSessions [R]ead (cwd/Session.vim)', silent = false })

--
-- E.g. "LenderUpdate.1759824438.2ndLoan":
--  e.g. 1726513513, 1726513523
vim.keymap.set('n', '<leader>yd', function()
  local unixtime = vim.fn.expand '<cword>'

  -- local num = nil
  -- find the sequential numbers at start of string or end of string
  local _, _, num = string.find(unixtime, '^([%d]+)')

  if num == nil or num == '' then
    _, _, num = string.find(unixtime, '([%d]+)$')
  end

  if num == nil or num == '' then
    _, _, num = string.find(unixtime, '([%d]+)')
  end

  local get_date = function(val)
    return os.date('%c', val)
  end

  if pcall(get_date, num) then
    print('unxitime: ' .. tostring(num) .. ' ' .. os.date('%c %z', num))
  else
    print(string.format('invalid unixtime %s', num))
  end
end, { desc = '[Y]our [d]ate from unixtime cword' })

if (vim.fn.executable 'jq') == 1 then
  -- E15: Invalid expression: "<80><fd>h. ! jq --sort-keys^M"
  -- NOTE: By default jq produces 'pretty'. `jq -c` is --copmact-output
  vim.keymap.set('n', '<leader>yj', '<cmd>. ! jq --sort-keys<cr>', { desc = '[y] [j]son pretty print' })
  vim.keymap.set('v', '<leader>yj', "<cmd>'<,'> ! jq --sort-keys<cr>", { buffer = true, desc = '[y] [j]son pretty print' })
  -- Sometems it is best not sorted.
  vim.keymap.set('n', '<leader>yk', '<cmd>. ! jq<cr>', { desc = '[y] [k] json pretty print, no sort' })
  vim.keymap.set('v', '<leader>yk', "<cmd>'<,'> ! jq<cr>", { buffer = true, desc = '[y] [k] json pretty print, no sort' })

  -- Rarely used but might be dug up in a pinch
  -- vim.keymap.set('n', '<leader>yjc', '<cmd>. ! jq --compact-output<cr>', { desc = '[y] [j]son [c]ompact-output' })
  -- vim.keymap.set('v', '<leader>yjc', "<cmd>'<,'> ! jq --compact-output<cr>", { buffer = true, desc = '[y] [j]son [c]ompact output' })g;
  -- jl for  backwords compatibility

  vim.keymap.set('n', '<leader>jl', '<cmd>. ! jq --sort-keys<cr>', { desc = '[y] [j]son pretty print' })
  vim.keymap.set('v', '<leader>jl', "<cmd>'<,'> ! jq --sort-keys<cr>", { buffer = true, desc = '[y] [j]son pretty print' })

  -- Extract JSON from a log line and show formatted in a float
  vim.keymap.set('n', '<leader>jx', function()
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1 -- 1-indexed

    -- Helper: find matching closer scanning forward from an opener.
    -- String-aware: braces inside JSON string literals are skipped, so a log
    -- payload whose values contain stray '{' (e.g. a stringified `json_log`
    -- field holding truncated/serialized data) still matches correctly. Honors
    -- backslash escapes so escaped quotes (\") inside JSON-in-JSON don't end the
    -- string early.
    local function find_matching_close(pos)
      local open = line:sub(pos, pos)
      local close = open == '{' and '}' or ']'
      local depth = 0
      local in_string = false
      local escaped = false
      for k = pos, #line do
        local c = line:sub(k, k)
        if in_string then
          if escaped then
            escaped = false
          elseif c == '\\' then
            escaped = true
          elseif c == '"' then
            in_string = false
          end
        elseif c == '"' then
          in_string = true
        elseif c == open then
          depth = depth + 1
        elseif c == close then
          depth = depth - 1
          if depth == 0 then
            return k
          end
        end
      end
      return nil
    end

    local json_str = nil

    -- Priority 1: Find the outermost JSON that contains the cursor
    for i = 1, col do
      local ch = line:sub(i, i)
      if ch == '{' or ch == '[' then
        local close_pos = find_matching_close(i)
        if close_pos and close_pos >= col then
          local candidate = line:sub(i, close_pos)
          if candidate ~= '[]' and candidate ~= '{}' then
            local ok, _ = pcall(vim.fn.json_decode, candidate)
            if ok then
              json_str = candidate
              break -- outermost wins
            end
          end
        end
      end
    end

    -- Priority 2: Find next valid JSON from cursor position forward
    if not json_str then
      for i = col, #line do
        local ch = line:sub(i, i)
        if ch == '{' or ch == '[' then
          local close_pos = find_matching_close(i)
          if close_pos then
            local candidate = line:sub(i, close_pos)
            if candidate ~= '[]' and candidate ~= '{}' then
              local ok, _ = pcall(vim.fn.json_decode, candidate)
              if ok then
                json_str = candidate
                break
              end
            end
          end
        end
      end
    end

    -- Priority 3: Fallback - scan right-to-left for longest valid JSON
    if not json_str then
      for i = #line, 1, -1 do
        local ch = line:sub(i, i)
        if ch == '}' or ch == ']' then
          local close = ch
          local open = close == '}' and '{' or '['
          local depth = 0
          for j = i, 1, -1 do
            local c = line:sub(j, j)
            if c == close then
              depth = depth + 1
            elseif c == open then
              depth = depth - 1
            end
            if depth == 0 then
              local candidate = line:sub(j, i)
              if candidate ~= '[]' and candidate ~= '{}' then
                local ok, _ = pcall(vim.fn.json_decode, candidate)
                if ok then
                  json_str = candidate
                  break
                end
              end
              break
            end
          end
          if json_str then
            break
          end
        end
      end
    end

    if not json_str then
      vim.notify('No valid JSON found on this line', vim.log.levels.WARN)
      return
    end

    -- Format with jq
    local formatted = vim.fn.systemlist('echo ' .. vim.fn.shellescape(json_str) .. ' | jq --sort-keys .')
    if vim.v.shell_error ~= 0 then
      -- Fallback: try without sort
      formatted = vim.fn.systemlist('echo ' .. vim.fn.shellescape(json_str) .. ' | jq .')
    end
    if vim.v.shell_error ~= 0 then
      formatted = { json_str }
    end

    -- Show in a float
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, formatted)
    vim.bo[buf].filetype = 'json'
    vim.bo[buf].bufhidden = 'wipe'
    vim.bo[buf].modifiable = false

    local width = math.min(math.max(40, #(formatted[1] or '') + 4), math.floor(vim.o.columns * 0.8))
    local height = math.min(#formatted, math.floor(vim.o.lines * 0.7))
    local win = vim.api.nvim_open_win(buf, true, {
      relative = 'cursor',
      width = width,
      height = height,
      col = 2,
      row = 1,
      style = 'minimal',
      border = 'rounded',
      title = ' JSON from log line (q/<Esc> to close) ',
      title_pos = 'center',
    })
    local function close_win()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end
    vim.keymap.set('n', 'q', close_win, { buffer = buf, silent = true })
    vim.keymap.set('n', '<Esc>', close_win, { buffer = buf, silent = true })
    vim.api.nvim_create_autocmd('WinLeave', {
      buffer = buf,
      once = true,
      callback = close_win,
    })
  end, { desc = 'E[x]tract JSON from log line' })

  -- Show the CSV/TSV row under the cursor as JSON in a float (independent of csvview)
  vim.keymap.set('n', '<leader>jc', function()
    local data_line = vim.api.nvim_get_current_line()
    if data_line:match '^%s*$' then
      vim.notify('No CSV data on this line', vim.log.levels.WARN)
      return
    end

    -- Delimiter: tab for tsv, else comma
    local is_tsv = vim.bo.filetype == 'tsv' or vim.fn.expand '%:e' == 'tsv'
    local delim = is_tsv and '\t' or ','

    -- RFC-4180-aware single-line splitter
    local function csv_split(line, d)
      local fields = {}
      local field = {}
      local in_quotes = false
      local i = 1
      local n = #line
      while i <= n do
        local c = line:sub(i, i)
        if in_quotes then
          if c == '"' then
            if line:sub(i + 1, i + 1) == '"' then
              field[#field + 1] = '"'
              i = i + 1
            else
              in_quotes = false
            end
          else
            field[#field + 1] = c
          end
        else
          if c == '"' and #field == 0 then
            in_quotes = true
          elseif c == d then
            fields[#fields + 1] = table.concat(field)
            field = {}
          else
            field[#field + 1] = c
          end
        end
        i = i + 1
      end
      fields[#fields + 1] = table.concat(field)
      return fields
    end

    local headers = csv_split(vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] or '', delim)
    local values = csv_split(data_line, delim)

    -- Build JSON in column order; keys/values escaped via json_encode
    local parts = {}
    local count = math.max(#headers, #values)
    for idx = 1, count do
      local key = headers[idx]
      if key == nil or key == '' then
        key = 'field_' .. idx
      end
      local val = values[idx] or ''
      parts[#parts + 1] = vim.fn.json_encode(key) .. ': ' .. vim.fn.json_encode(val)
    end
    local compact = '{' .. table.concat(parts, ',') .. '}'

    -- Pretty-print preserving order (jq . — NOT --sort-keys); raw fallback
    local formatted = vim.fn.systemlist('echo ' .. vim.fn.shellescape(compact) .. ' | jq .')
    if vim.v.shell_error ~= 0 then
      formatted = { compact }
    end

    -- Float (duplicated from jx recipe, intentionally not shared)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, formatted)
    vim.bo[buf].filetype = 'json'
    vim.bo[buf].bufhidden = 'wipe'
    vim.bo[buf].modifiable = false

    local width = math.min(math.max(40, #(formatted[1] or '') + 4), math.floor(vim.o.columns * 0.8))
    local height = math.min(#formatted, math.floor(vim.o.lines * 0.7))
    local win = vim.api.nvim_open_win(buf, true, {
      relative = 'cursor',
      width = width,
      height = height,
      col = 2,
      row = 1,
      style = 'minimal',
      border = 'rounded',
      title = ' CSV row as JSON (q/<Esc> to close) ',
      title_pos = 'center',
    })
    local function close_win()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end
    vim.keymap.set('n', 'q', close_win, { buffer = buf, silent = true })
    vim.keymap.set('n', '<Esc>', close_win, { buffer = buf, silent = true })
    vim.api.nvim_create_autocmd('WinLeave', {
      buffer = buf,
      once = true,
      callback = close_win,
    })
  end, { desc = '[j]son from [c]sv row' })
end

-- Convert a selected PHP array literal to JSON / YAML, in place.
--
-- Backed by bin/php-array-convert.php, which tokenises the snippet with PHP's
-- own lexer and rejects anything that could execute before evaluating it. Only
-- literal values convert: constants, variables, function calls (env(), config())
-- and interpolation are refused, because they have no JSON/YAML equivalent.
-- Full reference: docs/php-array-convert.md
if (vim.fn.executable 'php') == 1 then
  local converter = vim.fn.stdpath 'config' .. '/bin/php-array-convert.php'

  local function php_array_convert(format)
    -- Leave visual mode first: '< and '> describe the *previous* selection
    -- until the current one ends.
    vim.cmd [[execute "normal! \<Esc>"]]

    local first = vim.fn.line "'<"
    local last = vim.fn.line "'>"
    if first == 0 or last == 0 then
      vim.notify('No selection to convert', vim.log.levels.WARN)
      return
    end

    local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
    local result = vim.system({ 'php', converter, '--' .. format }, { stdin = table.concat(lines, '\n') }):wait()

    -- Deliberately not a `:'<,'>!cmd` filter (unlike the jq/yq maps above): a
    -- filter replaces the selection with whatever the command emitted, so a
    -- rejected snippet would be silently deleted. Rewrite only on exit 0.
    if result.code ~= 0 then
      local msg = vim.trim(result.stderr or '')
      vim.notify(msg ~= '' and msg or ('php-array-convert exited ' .. result.code), vim.log.levels.ERROR)
      return
    end

    local stdout = result.stdout or ''
    stdout = stdout:gsub('\n+$', '')
    vim.api.nvim_buf_set_lines(0, first - 1, last, false, vim.split(stdout, '\n'))
  end

  vim.keymap.set('x', '<leader>jp', function()
    php_array_convert 'json'
  end, { desc = '[j]son from [p]hp array (replaces selection)' })

  vim.keymap.set('x', '<leader>jy', function()
    php_array_convert 'yaml'
  end, { desc = '[j] php array to [y]aml (replaces selection)' })
end

-- Not as useful as jq but sometimes needed, if just to remember how to use yq
if (vim.fn.executable 'yq') == 1 then
  -- E15: Invalid expression: "<80><fd>h. ! jq --sort-keys^M "
  -- NOTE: -p, --input-format string [auto|a|yaml|y|json|j|props|p|csv|c|tsv|t|xml|x|base64|uri|toml|lua|l|ini|i] parse format for input. (default "auto")
  -- NOTE: -P is --prettyPrint
  vim.keymap.set('n', '<leader>yq', "<cmd>. ! yq -pjson -P 'sort_keys(..)'<cr>", { desc = "[y]aml to json [q] -pjson -P 'sort_keys(..)' ..." })
  vim.keymap.set(
    'v',
    '<leader>yq',
    "<cmd>'<,'> ! yq -pjson -P 'sort_keys(..)'<cr>",
    { buffer = true, desc = "[y]aml to json [q] -pjson -P 'sort_keys(..)' ..." }
  )
  -- Assuming we have yq available
  -- E.g. command! JsonToYaml %!yq -P
  -- command! JsonToYaml setf yaml
  vim.api.nvim_create_user_command('JsonToYaml', function()
    -- Save current buffer content, convert, and replace
    vim.cmd '%!yq -pjson -P'
    -- vim.cmd 'setf yaml' -- Set filetype to yaml
  end, { desc = 'Convert current buffer from JSON to YAML' })
end

vim.keymap.set('n', '<leader>^', '<cmd>:vsplit<bar>bp<cr>', { noremap = true, desc = 'Vertical split and switch to previous buffer' })
--local current_line = vim.api.nvim_get_current_line()
--local json = vim.fn.json_decode(current_line)
--local output = vim.fn.systemlist { 'jq', '-s' }, { input = json, capture_output = true, text = true }

-- https://stackoverflow.com/questions/4256697/vim-search-and-highlight-but-do-not-jump
vim.keymap.set('n', '*', '*``', { noremap = true, silent = true, desc = '(*) search, highlight, and stay on current search result' })

vim.keymap.set('n', '#', '#``', { noremap = true, silent = true, desc = '(#) search, highlight, and stay on current search result' })

vim.keymap.set('n', '||', '<cmd>lua MiniFiles.open()<CR>', { desc = '[||] Open MiniFiles' })
vim.keymap.set('n', '<C-w>V', '<cmd>vertical new<CR>', { desc = '[C-w] [V]ertical split new' })
vim.keymap.set('n', '<C-w>F', '<cmd>vertical wincmd F<CR>', { desc = '[C-w] open [F]ile under cursor to vsplit' })
vim.keymap.set('n', '<C-w>Q', 'ZQ<CR>', { desc = '[C-w] [Q]uit without saving!' })

vim.keymap.set('n', 'gcp', ':norm yygccp<CR>', { silent = true, expr = false, desc = 'Copy and comment current line and paste below' })
vim.keymap.set('n', 'gcP', ':norm yygccP<CR>', { silent = true, expr = false, desc = 'Copy and comment current line and paste above' })

vim.keymap.set('n', '<leader>Ts', '<cmd>split +term<CR>', { desc = '[T]erminal [s]plit' })
vim.keymap.set('n', '<leader>Tv', '<cmd>vsplit +term<CR>', { desc = '[T]erminal [v]split' })

vim.keymap.set('n', '<leader>tw', '<cmd>set wrap!<CR>', { desc = '[T]oggle [w]rap', silent = false })
vim.keymap.set('n', '<leader>tp', function()
  require('custom.prose').toggle()
end, { desc = '[T]oggle [p]rose mode' })

vim.keymap.set('n', '<leader>Z', function()
  require('zen-mode').toggle()
end, { desc = '[Z]enMode Toggle' })

-- This follows my general toggles start with 't' approach
vim.keymap.set('n', '<leader>tZ', function()
  require('zen-mode').toggle()
end, { desc = '[T]oggle [Z]enMode' })
-- Convert *.tsv to *.csv and actually convert tabs to commas
-- : for F in $(ls *.tsv); do echo $F; B=$(basename "$F" .tsv); echo "$B"; csvtool -t TAB -u COMMA col 1- "$F" > "$B.csv"; done
-- TODO: this is best put ins csvview.lua
vim.keymap.set('n', '<leader>tv', '<cmd>CsvViewToggle<CR>', { desc = '[T]oggle Cs[v]ViewEnable', silent = false })

-- Keymaps for MiniMap which are strangely useful
-- Wrapped in functions to defer MiniMap lookup (mini.map loads via VeryLazy)
vim.keymap.set('n', '<Leader>mc', function()
  MiniMap.close()
end, { desc = '[m]inimap [c]lose' })
vim.keymap.set('n', '<Leader>mf', function()
  MiniMap.toggle_focus()
end, { desc = '[m]inimap [f]ocus' })
vim.keymap.set('n', '<Leader>mo', function()
  MiniMap.open()
end, { desc = '[m]inimap [o]pen' })
vim.keymap.set('n', '<Leader>mr', function()
  MiniMap.refresh()
end, { desc = '[m]inimap [r]efresh' })
vim.keymap.set('n', '<Leader>ms', function()
  MiniMap.toggle_side()
end, { desc = '[m]inimap [s]ide' })
vim.keymap.set('n', '<Leader>mt', function()
  MiniMap.toggle()
end, { desc = '[m]inimap [t]oggle' })

-- vim.keymap.set('n', '<leader>gr', [[<cmd>:Git reflog --format='%C(yellow)%h%C(reset) %gs %C(green)%ad%C(reset)'<CR>]], { desc = '[G]it [r]eflog' })
vim.keymap.set('n', '<leader>gR', [[<cmd>:Git reflog --date=iso<CR>]], { desc = '[G]it [r]eflog --date=iso' })
vim.keymap.set(
  'n',
  '<leader>gr',
  [[<cmd>:Git for-each-ref --sort=committerdate refs/heads/ --format='%(HEAD) %(align:35)%(color:yellow)%(refname:short)%(color:reset)%(end) - %(color:red)%(objectname:short)%(color:reset) - %(align:40)%(contents:subject)%(end) - %(authorname) (%(color:green)%(committerdate:relative)%(color:reset))'<CR>]],
  { desc = '[G]it for-each-[r]eflog...' }
)
--[=[ vim.keymap.set(
  'n',
  '<leader>gr',
  [[<cmd>:Git for-each-ref --sort=committerdate refs/heads/ --format='%(HEAD) %(align:35)%(color:yellow)%(refname:short)%(color:reset)%(end) - %(color:red)%(objectname:short)%(color:reset) - %(align:40)%(contents:subject)%(end) - %(authorname) (%(color:green)%(committerdate:relative)%(color:reset))'<CR>]],
  { desc = '[G]it [r]eflog' }
) ]=]

--[[ FzfLua keymaps ]]
vim.keymap.set('n', '<leader>fB', [[<cmd>lua require('fzf-lua').git_branches()<cr>]], { desc = '[G]it [B]ranches (FzfLua)' })
vim.keymap.set('n', '<leader>gt', [[<cmd>lua require('fzf-lua').git_tags()<cr>]], { desc = '[G]it [T]ags (FzfLua)' })
vim.keymap.set('n', '<leader>fs', [[<cmd>lua require('fzf-lua').git_status()<cr>]], { desc = '[F]zfLua [S]tatus' })
vim.keymap.set('n', '<leader>fc', [[<cmd>lua require('fzf-lua').git_bcommits()<cr>]], { desc = '[F]zfLua Git Buffer [C]ommits' })
vim.keymap.set('n', '<leader>fC', [[<cmd>lua require('fzf-lua').git_commits()<cr>]], { desc = '[F]zfLua Git (Directory) [C]ommits' })
--[[ FzfLua has so many interesting methods: also available grep_cWORD]]
vim.keymap.set('n', '<leader>fw', [[<cmd>lua require('fzf-lua').grep_cword()<cr>]], { desc = '[F]zfLua c[w]ord' })
-- running out of f!
-- vim.keymap.set('n', '<leader>b/', [[<cmd>lua require('fzf-lua').grep_curbuf()<cr>]], { desc = 'FzfLua grep_cur[b/]uf' })
-- vim.keymap.set('n', '<leader>f/', [[<cmd>lua require('fzf-lua').grep_curbuf()<cr>]], { desc = '[F]zfLua [/] grep_curbuf' })

vim.keymap.set('n', '<leader>fb', function()
  require('fzf-lua').grep_curbuf { prompt = 'Grep Cur Buff> ', winopts = { title = 'Grep Current Buffer' } }
end, { desc = '[F]zfLua grep current [B]uffer' })
vim.keymap.set('n', '<leader>fp', function()
  require('fzf-lua').grep_project { prompt = 'Grep Project> ', winopts = { title = 'Grep Project' } }
end, { desc = '[F]zfLua grep [p]roject' })

vim.keymap.set('n', '<leader>fl', [[<cmd>lua require('fzf-lua').grep({resume=true})<cr>]], { desc = '[F]zfLua [l] grep last (resume=true)' })
vim.keymap.set('n', '<leader>fz', [[<cmd>FzfLua<cr>]], { desc = ':[F][z]fLua see all FzfLua methods' })
vim.keymap.set('n', '<leader>fF', [[<cmd>FzfLua files<cr>]], { desc = '[F]zfLua [F]iles' })
vim.keymap.set('n', '<leader>fg', function()
  require('fzf-lua').live_grep { hidden = false, prompt = 'Live Grep> ', winopts = { title = 'Live Grep' } }
end, { desc = '[F]zfLua live [g]rep' })
vim.keymap.set('n', '<leader>fd', [[<cmd>lua require('fzf-lua').diagnostics_document()<cr>]], { desc = '[F]zfLua live_[d]iagnostics_document)' })
vim.keymap.set('n', '<leader>fD', [[<cmd>lua require('fzf-lua').diagnostics_workspace()<cr>]], { desc = '[F]zfLua live_[D]iagnostics_workspace)' })
vim.keymap.set('n', '<leader>sM', function()
  require('telescope').extensions.media_files.media_files()
end, { desc = '[S]earch [M]edia files (Telescope)' })
vim.keymap.set(
  'n',
  '<leader>fh',
  [[<cmd>lua require('fzf-lua').live_grep({hidden = true})<cr>]],
  { desc = '[F]zfLua live_[g]rep show [h]idden ( -- to specify globs)' }
)

require('fzf-lua').setup {
  keymap = {
    fzf = {
      ['ctrl-q'] = 'select-all+accept',
    },
  },
}
vim.keymap.set({ 'n', 'v', 'i' }, '<C-x><C-f>', function()
  require('fzf-lua').complete_path()
end, { silent = true, desc = 'Fuzzy complete path' })
--[[
-- TODO:
-- https://stackoverflow.com/questions/916875/yank-file-name-path-of-current-buffer-in-vim
-- :let @" = expand("%")
-- then paste with ""p or :reg ?
-- or better to clipboard:
-- :let @+ = expand("%") or :let @+=@%
-- after/plugin/keymaps.lua
-- C-r "  "after/plugin/keymaps.lua""
--]]

-- Usage:
-- copyPath('full')
-- copyPath('name')
-- copyPath('absolute')
-- You should probably learn how to use % a bit better!
local function copyPath(type)
  local modifiers = {
    full = '%', -- relative path
    name = '%:t', -- filename only
    absolute = '%:p', -- absolute path
  }
  local filepath = vim.fn.expand(modifiers[type] or '%')
  vim.fn.setreg('+', '"' .. filepath .. '"')
  vim.fn.setreg('g', filepath)
  vim.notify(filepath .. '\n(yanked to "+ and "g)', vim.log.levels.INFO)
end

-- E.g. "after/plugin/keymaps.lua"
-- vim.keymap.set('n', '<leader>cf', copyFullPath, { desc = '[c]opy [f]ull path' })
vim.keymap.set('n', '<leader>yp', function()
  copyPath 'full'
end, { desc = '[y]ank [p]ath %' })
vim.keymap.set('n', '<leader>yP', function()
  copyPath 'absolute'
end, { desc = '[y]ank absolute [P]ath %:p' })
vim.keymap.set('n', '<leader>yn', function()
  copyPath 'name'
end, { desc = '[y]ank file[n]ame %:t' })
-- vim.keymap.set('n', 'sap', [[:norm sa<cmd>lua require'utils'.sudo_write()<CR>]], { silent = true })

vim.api.nvim_create_user_command('Format', function(args)
  local range = nil
  if args.count ~= -1 then
    local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
    range = {
      start = { args.line1, 0 },
      ['end'] = { args.line2, end_line:len() },
    }
  end
  require('conform').format { async = true, lsp_format = 'fallback', range = range }
end, { range = true })

-- Helper function to open fugitive and jump to the current file
local function open_fugitive_and_jump_to_file()
  -- Get the current file's path relative to git root
  local current_file = vim.fn.expand '%:t'
  if current_file == '' then
    current_file = nil
  end

  -- Open fugitive
  vim.cmd 'G'

  -- If we had a file, search for it in the fugitive buffer
  if current_file then
    vim.schedule(function()
      -- Search for the filename (case sensitive, no wrap, start from top)
      vim.fn.cursor(1, 1)
      local found = vim.fn.search(current_file, 'cW')
      if found == 0 then
        -- If not found, stay at the top
        vim.fn.cursor(1, 1)
      end
    end)
  end
end

vim.keymap.set('n', '<leader>gg', open_fugitive_and_jump_to_file, { silent = false, desc = '[G]oto:Fu[G]itive' })

-- Toggle fugitive with <leader>GG. Keymap chosen to be like <leader>gg
-- and not to conflict with other mappings.
vim.keymap.set('n', '<leader>GG', function()
  -- Check if fugitive buffer is already open in a window
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == 'fugitive' then
      vim.api.nvim_win_close(win, false)
      return
    end
  end
  -- Not open, so open it and jump to current file
  open_fugitive_and_jump_to_file()
end, { silent = false, desc = '[G]it Toggle fugitive' })
-- vim.api.nvim_set_keymap('n', '-', [[<cmd>lua require('window-picker').pick_window()<CR>]], { desc = 'pick[-]window', silent = true, noremap = true })

-- TreeSJ
vim.keymap.set('n', '<leader>tj', function()
  require('treesj').toggle()
end, { desc = '[T]oggle TreeS[J] split/join' })

-- Noice
vim.keymap.set('c', '<S-Enter>', function()
  require('noice').redirect(vim.fn.getcmdline())
end, { desc = 'Redirect Cmdline' })

-- Define a function to toggle Noice
local function toggle_noice()
  if vim.g.noice_enabled == nil or vim.g.noice_enabled == true then
    vim.cmd 'Noice disable'
    vim.g.noice_enabled = false
    vim.notify('Noice disabled', vim.log.levels.INFO)
  else
    vim.cmd 'Noice enable'
    vim.g.noice_enabled = true
    vim.notify('Noice enabled', vim.log.levels.INFO)
  end
end

-- More common than toggle line numbers see: tN
vim.keymap.set('n', '<leader>tn', toggle_noice, { desc = 'Toggle Noice enable/disable', silent = false })

-- Initialize the global variable to true when Noice is first loaded
vim.g.noice_enabled = true

vim.keymap.set('n', '<leader>sx', function()
  for _, client in ipairs(vim.lsp.get_clients()) do
    require('workspace-diagnostics').populate_workspace_diagnostics(client, 0)
  end
end, { desc = '[S]earch workspace diagnostics' })

-- https://vi.stackexchange.com/questions/39947/nvim-vim-o-cmdheight-0-looses-the-recording-a-macro-messages
vim.cmd [[ autocmd RecordingEnter * set cmdheight=1 ]]
vim.cmd [[ autocmd RecordingLeave * set cmdheight=0 ]]

if IsLaravelInComposer() then
  vim.cmd [[ autocmd BufWritePost *.php silent !./vendor/bin/pint %:p ]]
end

-- Abbreviations E.g.
-- insert mode xbd inserts strftime "%b %d", i.e. Jan 01
-- :ab[breviate] lists all abbreviations
-- :ab x<CR> shows abbreviations starting with x...
-- :verbose ab[breviate] xbd shows where it was defined (but says it was done by lua...)

--[[ @see https://pubs.opengroup.org/onlinepubs/009696799/functions/strftime.html {{{
  %a Replaced by the locale's abbreviated weekday name. [ tm_wday]
  %A Replaced by the locale's full weekday name. [ tm_wday]
  %b Replaced by the locale's abbreviated month name. [ tm_mon]
  %B Replaced by the locale's full month name. [ tm_mon]
  %c Replaced by the locale's appropriate date and time representation. (See the Base Definitions volume of IEEE Std 1003.1-2001, <time.h>.) %C Replaced by the year divided by 100 and truncated to an integer, as a decimal number [00,99]. [ tm_year]
  %d Replaced by the day of the month as a decimal number [01,31]. [ tm_mday]
  %D Equivalent to %m / %d / %y. [ tm_mon, tm_mday, tm_year]
  %e Replaced by the day of the month as a decimal number [1,31]; a single digit is preceded by a space. [ tm_mday]
  %F Equivalent to %Y - %m - %d (the ISO 8601:2000 standard date format). [ tm_year, tm_mon, tm_mday]
  %g Replaced by the last 2 digits of the week-based year (see below) as a decimal number [00,99]. [ tm_year, tm_wday, tm_yday]
  %G Replaced by the week-based year (see below) as a decimal number (for example, 1977). [ tm_year, tm_wday, tm_yday]
  %h Equivalent to %b. [ tm_mon]
  %H Replaced by the hour (24-hour clock) as a decimal number [00,23]. [ tm_hour]
  %I Replaced by the hour (12-hour clock) as a decimal number [01,12]. [ tm_hour]
  %j Replaced by the day of the year as a decimal number [001,366]. [ tm_yday]
  %m Replaced by the month as a decimal number [01,12]. [ tm_mon]
  %M Replaced by the minute as a decimal number [00,59]. [ tm_min]
  %n Replaced by a <newline>.
  %p Replaced by the locale's equivalent of either a.m. or p.m. [ tm_hour]
  %r Replaced by the time in a.m. and p.m. notation; [CX] [Option Start]  in the POSIX locale this shall be equivalent to %I : %M : %S %p. [Option End] [ tm_hour, tm_min, tm_sec]
  %R Replaced by the time in 24-hour notation ( %H : %M ). [ tm_hour, tm_min]
  %S Replaced by the second as a decimal number [00,60]. [ tm_sec]
  %t Replaced by a <tab>.
  %T Replaced by the time ( %H : %M : %S ). [ tm_hour, tm_min, tm_sec]
  %u Replaced by the weekday as a decimal number [1,7], with 1 representing Monday. [ tm_wday]
  %U Replaced by the week number of the year as a decimal number [00,53]. The first Sunday of January is the first day of week 1; days in the new year before this are in week 0. [ tm_year, tm_wday, tm_yday]
  %V Replaced by the week number of the year (Monday as the first day of the week) as a decimal number [01,53]. If the week containing 1 January has four or more days in the new year, then it is considered week 1. Otherwise, it is the last week of the previous year, and the next week is week 1. Both January 4th and the first Thursday of January are always in week 1. [ tm_year, tm_wday, tm_yday]
  %w Replaced by the weekday as a decimal number [0,6], with 0 representing Sunday. [ tm_wday]
  %W Replaced by the week number of the year as a decimal number [00,53]. The first Monday of January is the first day of week 1; days in the new year before this are in week 0. [ tm_year, tm_wday, tm_yday]
  %x Replaced by the locale's appropriate date representation. (See the Base Definitions volume of IEEE Std 1003.1-2001, <time.h>.)
  %X Replaced by the locale's appropriate time representation. (See the Base Definitions volume of IEEE Std 1003.1-2001, <time.h>.)
  %y Replaced by the last two digits of the year as a decimal number [00,99]. [ tm_year]
  %Y Replaced by the year as a decimal number (for example, 1997). [ tm_year]
  %z Replaced by the offset from UTC in the ISO 8601:2000 standard format ( +hhmm or -hhmm ), or by no characters if no timezone is determinable. For example, "-0430" means 4 hours 30 minutes behind UTC (west of Greenwich). [CX] [Option Start]  If tm_isdst is zero, the standard time offset is used. If tm_isdst is greater than zero, the daylight savings time offset is used. If tm_isdst is negative, no characters are returned. [Option End] [ tm_isdst]
  %Z Replaced by the timezone name or abbreviation, or by no bytes if no timezone information exists. [ tm_isdst]
  %% Replaced by %.
}}}--]]

--[[ 
xabd  Thu Apr 24
xd    24Apr2025
xdate 2025-04-24
xdc   Thu 24 Apr 2025 09:42:02 AM PDT
xdd   Thu 24Apr2025 
xdt   Thursday April 24, 2025 09:38:25 PDT 
]]
vim.cmd 'iab <expr> xabd (strftime("%a %b %d"))'
vim.cmd 'iab <expr> xd (strftime("%d%b%Y"))'
vim.cmd 'iab <expr> xdate (strftime("%Y-%m-%d"))'
vim.cmd 'iab <expr> xdc (strftime("%c %Z"))'
vim.cmd 'iab <expr> xdd (strftime("%a %d%b%Y"))'
vim.cmd 'iab <expr> xdt (strftime("%A %B %e, %Y %T %Z"))'

-- These are just typos or misspellings that I make often
vim.cmd 'iab funciton function'
vim.cmd 'iab teh the'

--[[ Neovide ]]
if vim.g.neovide then
  vim.keymap.set({ 'n', 'v' }, '<C-+>', ':lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor + 0.1<CR>')
  vim.keymap.set({ 'n', 'v' }, '<C-->', ':lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor - 0.1<CR>')
  vim.keymap.set({ 'n', 'v' }, '<C-0>', ':lua vim.g.neovide_scale_factor = 1<CR>') -- Reset to default
end

--- Generate a function annotation using Neogen for the function at or under the cursor.
--- This command uses the 'neogen' plugin to create documentation comments.
function CommentFunctionUnderCursor()
  require('neogen').generate { type = 'func' }
end

vim.api.nvim_create_user_command(
  'CommentFunction',
  CommentFunctionUnderCursor,
  { desc = 'Generate function annotation using Neogen for function under cursor' }
)

vim.api.nvim_create_user_command('BrowserSync', function()
  vim.fn.system "browser-sync start --server --files '*.html,*.xhtml,*.css,*.js'"
end, {})

-- Custom <C-g> that shows basename first (always visible), then full path
-- Copies to "g register for easy pasting. Use 1<C-g> for absolute path.
vim.keymap.set('n', '<C-g>', function()
  local count = vim.v.count
  local basename = vim.fn.expand '%:t'
  local filepath = count >= 1 and vim.fn.expand '%:p' or vim.fn.expand '%:~:.'
  local modified = vim.bo.modified and ' [+]' or ''
  local readonly = vim.bo.readonly and ' [RO]' or ''
  local line_info = string.format('  (%d/%d)', vim.fn.line '.', vim.fn.line '$')

  -- Format the size for display (e.g., human-readable format)
  local function format_size(bytes)
    local sizes = { 'B', 'KB', 'MB', 'GB' }
    local i = 0
    local size = bytes
    while size >= 1024 and i < #sizes do
      size = size / 1024.0
      i = i + 1
    end
    -- Use string.format for one decimal place
    return string.format('%.1f%s', size, sizes[i + 1])
  end

  -- Copy filepath to "+" (system clipboard) and "g registers
  vim.fn.setreg('+', filepath)
  vim.fn.setreg('g', filepath)

  -- Basename first line, path second line, register hint third
  local formatted_size = format_size(vim.fn.getfsize(vim.fn.expand '%:p'))
  local path_type = count >= 1 and 'absolute' or 'relative'
  local msg = basename .. modified .. readonly .. line_info .. '\n' .. filepath .. '\n("+ and "g = ' .. path_type .. ' path)' .. '\nSize = ' .. formatted_size

  vim.notify(msg, vim.log.levels.INFO)
end, { desc = 'Show file info (basename first), yank to "+ and "g' })

-- Custom :Pwd that shows leaf directory first (always visible), then full path
-- Same UX pattern as <C-g> above: most important info first.
-- Copies to "+" (system clipboard) and "g register. Use :Pwd! for non-~ (absolute) path.
vim.api.nvim_create_user_command('Pwd', function(opts)
  local cwd = vim.fn.getcwd()
  local display_path = opts.bang and cwd or vim.fn.fnamemodify(cwd, ':~')
  local leaf = vim.fn.fnamemodify(cwd, ':t')
  local path_type = opts.bang and 'absolute' or '~ path'

  vim.fn.setreg('+', display_path)
  vim.fn.setreg('g', display_path)

  local msg = leaf .. '/\n' .. display_path .. '\n("+ and "g = ' .. path_type .. ')'
  vim.notify(msg, vim.log.levels.INFO)
end, { bang = true, desc = 'Show cwd (leaf first), yank to "+ and "g. Use ! for absolute.' })

-- Redirect :pwd to :Pwd so muscle memory works
vim.cmd [[cnoreabbrev <expr> pwd (getcmdtype() == ':' && getcmdline() ==# 'pwd') ? 'Pwd' : 'pwd']]
