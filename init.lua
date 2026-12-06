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
o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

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

map('n', '<esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })
map('t', '<esc><esc>', '<c-\\><c-n>', { desc = 'Exit terminal mode' })
map({ 'n', 'x' }, '<leader>y', [["+y]], { desc = 'Yank to system clipboard' })
map({ 'n', 'x' }, '<leader>p', [["+p]], { desc = 'Paste from system clipboard' })
map('n', '<leader>yr', ':let @+=expand("%:.") | echomsg "Copied path: " . expand("%:.")<CR>', { desc = 'Copy path (relative)' })
map('n', '<leader>ya', ':let @+=expand("%:p") | echomsg "Copied path: " . expand("%:p")<CR>', { desc = 'Copy path (absolute)' })
map('n', '<leader>tu', function()
  vim.cmd.packadd 'nvim.undotree'
  require('undotree').open()
end, { desc = 'Undotree' })

--------------------------------------------------------------------------------
--- Autocmds
--------------------------------------------------------------------------------
local augroup = vim.api.nvim_create_augroup('user_core', { clear = true })

vim.api.nvim_create_autocmd('LspProgress', {
  group = augroup,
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

vim.api.nvim_create_autocmd('PackChanged', {
  group = augroup,
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd 'nvim-treesitter'
      end
      vim.cmd 'TSUpdate'
    end
  end,
})

require 'plugins'
