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
    on_jump = function()
      vim.diagnostic.open_float()
    end,
  },
}

--------------------------------------------------------------------------------
--- Keymaps
--------------------------------------------------------------------------------
local map = vim.keymap.set

map('n', '<esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })
map({ 'n', 'x' }, '<leader>y', [["+y]], { desc = 'Yank to system clipboard' })
map({ 'n', 'x' }, '<leader>p', [["+p]], { desc = 'Paste from system clipboard' })
map('n', '<leader>yr', ':let @+=expand("%:.") | echomsg "Copied path: " . expand("%:.")<CR>', { desc = 'Copy path (relative)' })
map('n', '<leader>ya', ':let @+=expand("%:p") | echomsg "Copied path: " . expand("%:p")<CR>', { desc = 'Copy path (absolute)' })
map('n', '<leader>tl', '<cmd>Lazy<cr>', { desc = 'Lazy' })

--------------------------------------------------------------------------------
--- Autocmds
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd('LspProgress', {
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

--------------------------------------------------------------------------------
--- Plugins
--------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'

if not vim.uv.fs_stat(lazypath) then
  local repo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system { 'git', 'clone', '--filter=blob:none', repo, '--branch=stable', lazypath }
end

vim.opt.rtp:prepend(lazypath)

require('lazy').setup {
  spec = { { import = 'plugins' } },
  install = { colorscheme = { 'catppuccin-nvim' } },
  rocks = { enabled = false },
}
