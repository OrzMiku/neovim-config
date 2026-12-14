vim.g.mapleader = ' '

--------------------------------------------------------------------------------
--- Options
--------------------------------------------------------------------------------
local o = vim.o

-- UI
o.number = true
o.cursorline = true
o.list = true
o.scrolloff = 3
o.signcolumn = 'yes'
o.winborder = 'rounded'
require('vim._core.ui2').enable {
  enable = true,
  msg = {
    targets = {
      progress = 'msg',
    },
  },
}

-- Editing
o.undofile = true
o.expandtab = true
o.tabstop = 2
o.softtabstop = 2
o.shiftwidth = 2
o.shiftround = true
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.splitbelow = true
o.splitright = true
vim.cmd.packadd 'cfilter'
vim.cmd.packadd 'nvim.difftool'

-- Folding
o.foldtext = ''
o.foldlevel = 99
o.foldmethod = 'expr'
o.foldexpr = vim.treesitter.foldexpr

-- Diagnostic
vim.diagnostic.config {
  severity_sort = true,
  virtual_text = true,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

--------------------------------------------------------------------------------
--- Keymaps
--------------------------------------------------------------------------------
local map = vim.keymap.set

map({ 'n', 'i', 's' }, '<esc>', function()
  if vim.v.hlsearch == 1 then
    vim.cmd.nohlsearch()
  end
  return '<esc>'
end, { expr = true, desc = 'Clear search highlight' })
map('t', '<esc><esc>', '<c-\\><c-n>', { desc = 'Exit terminal mode' })
map({ 'n', 'x' }, '<leader>y', [["+y]], { desc = 'Yank to system clipboard' })
map({ 'n', 'x' }, '<leader>p', [["+p]], { desc = 'Paste from system clipboard' })
map('n', '<leader>Yr', function()
  local path = vim.fn.expand '%:.'
  vim.fn.setreg('+', path)
  vim.notify('Copied path: ' .. path)
end, { desc = 'Copy path (relative)' })
map('n', '<leader>Ya', function()
  local path = vim.fn.expand '%:p'
  vim.fn.setreg('+', path)
  vim.notify('Copied path: ' .. path)
end, { desc = 'Copy path (absolute)' })
map('n', '<leader>th', '<cmd>checkhealth vim.lsp<cr>', { desc = 'Checkhealth: LSP' })
map('n', '<leader>tp', '<cmd>checkhealth vim.pack<cr>', { desc = 'Checkhealth: plugins' })
map('x', '>', '>gv', { desc = 'Indent right, keep selection' })
map('x', '<', '<gv', { desc = 'Indent left, keep selection' })
map('n', '<leader>tu', function()
  vim.cmd.packadd 'nvim.undotree'
  require('undotree').open()
end, { desc = 'Undotree' })

--------------------------------------------------------------------------------
--- Autocmds
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('user_core', { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    vim.api.nvim_echo({ { value.message or 'done' } }, false, {
      id = 'lsp.' .. ev.data.params.token,
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})

require 'plugins'
