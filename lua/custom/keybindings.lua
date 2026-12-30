-- Existing keybindings
vim.keymap.set('n', '<leader>rp', function()
  vim.fn.setreg('+', vim.fn.expand '%:p:.')
end, { desc = 'Copy file [p]ath' })

vim.keymap.set('n', '<leader>rP', function()
  vim.fn.setreg('+', vim.fn.expand '%:p')
end, { desc = 'Copy absolute file [P]ath' })

vim.api.nvim_set_keymap('n', 'grE', '<cmd>lua vim.diagnostic.goto_prev()<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', 'gre', '<cmd>lua vim.diagnostic.goto_next()<CR>', { noremap = true, silent = true })

-- -- Blackhole register keybindings
-- -- d deletes without copying (blackhole register)
-- vim.keymap.set('n', 'd', '"_d', { desc = 'Delete to blackhole register' })
-- vim.keymap.set('v', 'd', '"_d', { desc = 'Delete to blackhole register' })
-- vim.keymap.set('n', 'D', '"_D', { desc = 'Delete line to blackhole register' })

-- Paste over text without copying to register
vim.keymap.set('v', 'p', '"_dP', { desc = 'Paste over without copying' })

-- Comment toggle with Cmd+/ (D-/)
vim.keymap.set('n', '<D-/>', 'gcc', { desc = 'Toggle comment line', remap = true })
vim.keymap.set('v', '<D-/>', 'gc', { desc = 'Toggle comment selection', remap = true })
vim.keymap.set('i', '<D-/>', '<C-o>gcc', { desc = 'Toggle comment line', remap = true })

-- Save with Cmd+S (D-s)
vim.keymap.set('n', '<D-s>', '<cmd>w<cr>', { desc = 'Save file' })
vim.keymap.set('i', '<D-s>', '<C-o><cmd>w<cr>', { desc = 'Save file' })
vim.keymap.set('v', '<D-s>', '<C-c><cmd>w<cr>', { desc = 'Save file' })

-- Tab management
vim.keymap.set('n', '<leader>x', '<Cmd>BufferClose<CR>', { desc = 'Close tab' })

-- Splits (move between them with <C-h/j/k/l>, see init.lua)
vim.keymap.set('n', '<leader>v', '<Cmd>vsplit<CR>', { desc = 'Split right' })
vim.keymap.set('n', '<leader>V', '<Cmd>split<CR>', { desc = 'Split below' })
vim.keymap.set('n', '<leader>q', '<Cmd>close<CR>', { desc = 'Close split' })

-- Reminder rows: which-key only opens on <leader>, so mirror the direct tab/split
-- keys there. Each row shows the real key (H, <C-h>, ...) and also works if pressed.
for _, m in ipairs {
  { 'H', 'Previous tab' },
  { 'L', 'Next tab' },
  { '<C-p>', 'Pick tab by letter' },
  { '<C-h>', 'Go to left split' },
  { '<C-j>', 'Go to split below' },
  { '<C-k>', 'Go to split above' },
  { '<C-l>', 'Go to right split' },
} do
  vim.keymap.set('n', '<leader>' .. m[1], m[1], { desc = m[2] .. ' (no leader needed)', remap = true })
end

-- Closing buffers
vim.keymap.set('n', '<leader>bC', '<Cmd>BufferClose!<CR>', { desc = 'Close (Force)' })
vim.keymap.set('n', '<leader>bo', '<Cmd>BufferCloseAllButCurrent<CR>', { desc = 'Close All But Current' })
vim.keymap.set('n', '<leader>bO', '<Cmd>BufferCloseAllButPinned<CR>', { desc = 'Close All But Pinned' })

-- Pinning
vim.keymap.set('n', '<leader>bP', '<Cmd>BufferPin<CR>', { desc = 'Pin/Unpin' })
