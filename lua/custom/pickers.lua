-- Snacks picker keymaps. Moved out of the old telescope spec (telescope removed).
-- Snacks is lazy=false, so the global is ready when this file is required.
-- Pickers powered by Snacks. All share ONE sidebar so file explorer / search / grep
-- swap content in a single VSCode-style left panel.
--
-- IMPORTANT: closing the old picker must happen BEFORE the new picker creates its
-- split (doing it from picker.on_show corrupts the split layout — nvim collapses
-- to half-height because the close runs while the new split is being built).
-- Teardown is also async (picker:close() only schedules the window destroy), so
-- when something was closed the replacement must open on the NEXT tick: opening
-- in the same tick puts two sidebars on screen and the resulting WinResized
-- fires into the half-destroyed picker (see the List.update guard below).
local function close_others(keep_source)
  local closed = false
  for _, p in ipairs(Snacks.picker.get()) do
    if not keep_source or p.opts.source ~= keep_source then
      p:close()
      closed = true
    end
  end
  return closed
end
local function swap_to(open_fn)
  if close_others() then
    vim.schedule(open_fn) -- runs after the closed picker's scheduled teardown
  else
    open_fn()
  end
end
local function focus_or_open(source, open_fn)
  local pickers = Snacks.picker.get({ source = source })
  if #pickers > 0 then
    pickers[1]:focus() -- already open in the sidebar: just focus it
    return
  end
  swap_to(open_fn)
end
-- For pickers that don't need focus-if-open semantics, just close-then-open.
local function pick(open_fn)
  return function()
    swap_to(open_fn)
  end
end

-- snacks.nvim race (still present in v2.31): a closing picker's list window can
-- receive WinResized before its deferred teardown deletes the autocmd, and the
-- re-render indexes the already-nil `picker` field (list.lua:581). No-op instead.
local List = require 'snacks.picker.core.list'
local list_update = List.update
function List:update(...)
  if not self.picker then
    return
  end
  return list_update(self, ...)
end
-- File explorer + git/buffer views live in the same sidebar as search
vim.keymap.set('n', '<leader>e', function() focus_or_open('explorer', function() Snacks.explorer() end) end, { desc = '[E]xplorer (sidebar)' })
vim.keymap.set('n', '<leader>E', pick(function() Snacks.explorer { cwd = vim.uv.cwd() } end), { desc = '[E]xplorer (cwd)' })
vim.keymap.set('n', '<leader>ge', function() focus_or_open('git_status', Snacks.picker.git_status) end, { desc = 'Git Explorer (status)' })
vim.keymap.set('n', '<leader>be', function() focus_or_open('buffers', Snacks.picker.buffers) end, { desc = '[B]uffer Explorer' })
vim.keymap.set('n', '<leader>F', function() focus_or_open('files', Snacks.picker.files) end, { desc = 'Find [F]iles' })
vim.keymap.set('n', '<leader>G', function() focus_or_open('grep', Snacks.picker.grep) end, { desc = '[G]rep (focus or open)' })
vim.keymap.set('n', '<leader>sw', pick(Snacks.picker.grep_word), { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sh', pick(Snacks.picker.help), { desc = '[S]earch [H]elp' })
-- Keymaps open as a centered popup (see snacks.lua sources.keymaps), not
-- sidebar content — so no close_others/pick() here; the sidebar stays put.
vim.keymap.set('n', '<leader>sk', function() Snacks.picker.keymaps() end, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>s.', pick(Snacks.picker.recent), { desc = '[S]earch Recent Files' })
vim.keymap.set('n', '<leader><leader>', pick(Snacks.picker.buffers), { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>/', pick(Snacks.picker.lines), { desc = '[/] Fuzzily search in current buffer' })
