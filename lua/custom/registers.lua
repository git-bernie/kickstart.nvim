-- Look up security findings (S203) and decisions (D527) without leaving Neovim.
--
-- Findings come from the shell script `sr -l` (~/work/dotfiles/bin), so
-- filtering and order match the terminal. Decisions are read from the queue
-- files here: `dq -l` lists only open ones, and this search needs them all,
-- decided (✓), snoozed (~) and archived included.
--
--   :Sr [203 | words]    go to finding S203, or list findings (words filter)
--   :Dq[!] [527 | words] same for decisions; ! = the personal queue
--   go_to_cursor()       go to the S or D number under the cursor
--
-- D numbers exist in both the work and personal queues with different
-- meanings, so without ! the queue follows the file you are in: personal for
-- ~/.claude and ~/work/dotfiles, work for everything else.
local M = {}

local HOME = vim.env.HOME
local REGISTER = HOME .. '/work/assetdirect/tickets/docs/local/security-register.md'

local function queue_dir(personal)
  return HOME .. (personal and '/.claude' or '/.contexts/work/.claude')
end

---Is the current file part of the personal setup?
local function in_personal()
  local path = vim.fn.resolve(vim.api.nvim_buf_get_name(0))
  return vim.startswith(path, HOME .. '/.claude/') or vim.startswith(path, HOME .. '/work/dotfiles/')
end

---Describe one kind of item: where it lives and how its first line looks.
---@param kind 'S'|'D'
---@param personal? boolean
local function source(kind, personal)
  if kind == 'S' then
    return {
      files = { REGISTER },
      cmd = { 'sr', '-l' },
      title = 'Security findings',
      starts = function(line)
        return line:match '^| S(%d+) |'
      end,
    }
  end
  local dir = queue_dir(personal)
  return {
    files = { dir .. '/decisions.md', dir .. '/decisions-archive.md' },
    title = personal and 'Decisions (personal)' or 'Decisions (work)',
    starts = function(line)
      return line:match '^%- %[.%] .-%*%*D(%d+)%*%*'
    end,
  }
end

---Map every ID to its file, line number and full text. First match wins, so
---the live queue beats the archive. Also returns every entry as a list, since
---the archive reuses some IDs.
local function index(src)
  local found, all = {}, {}
  for _, file in ipairs(src.files) do
    if vim.fn.filereadable(file) == 1 then
      local current
      for lnum, line in ipairs(vim.fn.readfile(file)) do
        local id = src.starts(line)
        if id then
          current = { id = id, starts = src.starts, file = file, lnum = lnum, lines = { line } }
          found[id] = found[id] or current
          all[#all + 1] = current
        elseif current and line:match '^%s+%S' then
          table.insert(current.lines, line)
        else
          current = nil
        end
      end
    end
  end
  return found, all
end

local function open(entry)
  vim.cmd "normal! m'" -- so Ctrl+o comes back here, also within one file
  if vim.fn.resolve(vim.api.nvim_buf_get_name(0)) ~= vim.fn.resolve(entry.file) then
    vim.cmd.edit(vim.fn.fnameescape(entry.file))
  end
  if entry.file == REGISTER then
    -- The table plugin draws the whole table as one block, so the view can't
    -- reach a row. Show the register as plain text (<leader>tM turns it back).
    vim.cmd 'silent! Markview disable'
  end
  -- Other sessions edit these files, so a buffer that was already open can
  -- differ from the disk. Find the item in the buffer itself.
  vim.cmd 'silent! checktime'
  local target = entry.lnum
  for lnum, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    if entry.starts(line) == entry.id then
      target = lnum
      break
    end
  end
  vim.api.nvim_win_set_cursor(0, { math.min(target, vim.api.nvim_buf_line_count(0)), 0 })
  vim.cmd 'normal! zvzt'
end

---@param kind 'S'|'D'
---@param id string digits only
---@param personal? boolean
function M.go(kind, id, personal)
  local src = source(kind, personal)
  local entry = index(src)[id]
  if entry then
    open(entry)
  else
    vim.notify(('%s%s not found in %s'):format(kind, id, src.title), vim.log.levels.WARN)
  end
end

---Preview text: a table row becomes one paragraph per cell.
local function preview_text(kind, entry)
  if kind == 'D' then
    return table.concat(entry.lines, '\n')
  end
  local row = entry.lines[1]:gsub('^| ', ''):gsub(' |%s*$', '')
  return (row:gsub(' | ', '\n\n'))
end

---Every decision: open, snoozed, decided, then the archive; newest first in each.
---@param words string[] each must match the ID, project or question
local function decision_items(src, words)
  local _, all = index(src)
  local items = {}
  for pos, entry in ipairs(all) do
    local mark, rest = entry.lines[1]:match '^%- %[(.)%] .-%*%*D%d+%*%*[%s·]*(.*)'
    local state = ({ [' '] = 0, ['~'] = 1 })[mark] or 2
    local archived = entry.file ~= src.files[1]
    local parts = vim.split(rest:gsub('%*%*', ''):gsub('`', ''), '%s*·%s*')
    local text = rest
    if #parts >= 3 then
      text = ('%-10s %-12s %s%s'):format(parts[2]:sub(1, 10), parts[1]:sub(1, 12), ({ [0] = '', '~ ', '✓ ' })[state], table.concat(parts, ' · ', 3))
    end
    text = ('%-5s %s'):format('D' .. entry.id, text)
    local haystack = text:lower()
    local matches = vim.iter(words):all(function(word)
      return haystack:find(word:lower(), 1, true) ~= nil
    end)
    if matches then
      items[#items + 1] = {
        text = text,
        entry = entry,
        preview = { text = preview_text('D', entry), ft = 'markdown' },
        rank = { archived and 3 or state, -tonumber(entry.id), pos },
      }
    end
  end
  table.sort(items, function(a, b)
    for i, value in ipairs(a.rank) do
      if value ~= b.rank[i] then
        return value < b.rank[i]
      end
    end
    return false
  end)
  return items
end

---Open findings, as listed by `sr -l`. Returns nil if the script failed.
---@param words string[]
local function finding_items(src, words)
  -- COLUMNS sets how much text the script prints per line; the picker cuts it.
  local out = vim.system(vim.list_extend(src.cmd, words), { text = true, env = { COLUMNS = '300' } }):wait()
  if out.code ~= 0 then
    vim.notify(vim.trim(out.stderr), vim.log.levels.ERROR)
    return
  end
  local entries, items = index(src), {}
  for line in vim.gsplit(out.stdout, '\n') do
    local id = line:match '^S(%d+)%s'
    if id and entries[id] then
      items[#items + 1] = {
        text = line,
        entry = entries[id],
        preview = { text = preview_text('S', entries[id]), ft = 'markdown' },
      }
    end
  end
  return items
end

---@param kind 'S'|'D'
---@param words? string[]
---@param personal? boolean
function M.list(kind, words, personal)
  local src = source(kind, personal)
  local items = (kind == 'D' and decision_items or finding_items)(src, words or {})
  if not items then
    return
  end
  if #items == 0 then
    vim.notify(src.title .. ': ' .. (kind == 'D' and 'nothing matches' or 'nothing open matches'), vim.log.levels.INFO)
    return
  end
  require('snacks').picker.pick {
    title = src.title,
    items = items,
    preview = 'preview',
    -- Keep the order built above (most severe or open first) and match whole
    -- strings, as `sr -l words` does.
    sort = { fields = { 'idx' } },
    matcher = { fuzzy = false },
    win = { preview = { wo = { wrap = true, linebreak = true } } },
    format = function(item)
      return { { item.text:match '^%S+%s+', 'Number' }, { (item.text:gsub('^%S+%s+', '')) } }
    end,
    confirm = function(picker, item)
      picker:close()
      if item then
        open(item.entry)
      end
    end,
  }
end

---Go to the S or D number under the cursor, or the only one on the line.
function M.go_to_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local ids, start = {}, 1
  while true do
    local s, e, kind, id = line:find('%f[%w]([SD])(%d+)%f[^%w]', start)
    if not s then
      break
    end
    ids[#ids + 1] = { kind = kind, id = id }
    if col >= s and col <= e then
      ids = { ids[#ids] }
      break
    end
    start = e + 1
  end
  if #ids ~= 1 then
    vim.notify('Put the cursor on an S or D number, such as S203 or D527', vim.log.levels.WARN)
    return
  end
  M.go(ids[1].kind, ids[1].id, in_personal())
end

---Run :Sr or :Dq. One number goes to that item, anything else filters the list.
---@param kind 'S'|'D'
---@param args string[]
---@param personal? boolean
function M.command(kind, args, personal)
  personal = personal or in_personal()
  local id = #args == 1 and args[1]:upper():match('^' .. kind .. '?(%d+)$')
  if id then
    M.go(kind, id, personal)
  else
    M.list(kind, args, personal)
  end
end

return M
