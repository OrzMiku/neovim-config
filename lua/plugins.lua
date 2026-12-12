--------------------------------------------------------------------------------
--- Startup
--------------------------------------------------------------------------------
vim.g['chezmoi#use_tmp_buffer'] = true

vim.pack.add {
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
  'https://github.com/nvim-mini/mini.icons',
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/alker0/chezmoi.vim',
  'https://github.com/nvim-treesitter/nvim-treesitter',
}

require('catppuccin').setup {}
vim.cmd.colorscheme 'catppuccin-nvim'

local icons = require 'mini.icons'
icons.setup {}
icons.mock_nvim_web_devicons()

require('oil').setup {}
vim.keymap.set('n', '-', '<cmd>Oil<cr>', { desc = 'Open parent directory' })

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

--------------------------------------------------------------------------------
--- Deferred
--------------------------------------------------------------------------------
vim.schedule(function()
  vim.pack.add {
    'https://github.com/mason-org/mason.nvim',
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/ibhagwan/fzf-lua',
    'https://github.com/stevearc/conform.nvim',
    'https://github.com/lewis6991/gitsigns.nvim',
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/NeogitOrg/neogit',
    'https://github.com/esmuellert/codediff.nvim',
    'https://github.com/nvim-mini/mini.indentscope',
    'https://github.com/folke/which-key.nvim',
    'https://github.com/brianhuster/live-preview.nvim',
    'https://github.com/nabekou29/open-by-http.nvim',
  }

  local map = vim.keymap.set

  -- mason & lsp
  require('mason').setup {}
  map('n', '<leader>tm', '<cmd>Mason<cr>', { desc = 'Mason' })
  vim.lsp.config('stylelint_lsp', {
    settings = {
      stylelint = {
        validate = { 'css', 'postcss', 'scss', 'less' },
      },
    },
  })
  vim.lsp.enable {
    'nixd',
    'tsrs',
    'lua_ls',
    'eslint',
    'cssls',
    'css_variables',
    'cssmodules_ls',
    'stylelint_lsp',
    'jsonls',
  }

  -- fzf-lua
  local fzf = require 'fzf-lua'
  fzf.setup {
    fzf_colors = true,
    ui_select = {},
  }
  map('n', '<leader>ff', fzf.files, { desc = 'Find files' })
  map('n', '<leader>fb', fzf.buffers, { desc = 'Find buffers' })
  map('n', '<leader>fo', fzf.oldfiles, { desc = 'Find old files' })
  map('n', '<leader>sg', fzf.live_grep, { desc = 'Live grep' })
  map('n', '<leader>fh', fzf.helptags, { desc = 'Find help' })
  map('n', '<leader>fk', fzf.keymaps, { desc = 'Find keymaps' })
  map('n', '<leader>f?', fzf.builtin, { desc = 'Find pickers' })
  map('n', '<leader>f.', fzf.resume, { desc = 'Resume last search' })
  map('n', '<leader>sb', fzf.blines, { desc = 'Lines in buffer' })
  map('n', '<leader>sw', fzf.grep_cword, { desc = 'Grep word under cursor' })
  map('n', 'gO', fzf.lsp_document_symbols, { desc = 'Document symbols' })
  map('n', 'gW', fzf.lsp_workspace_symbols, { desc = 'Workspace symbols' })
  map({ 'n', 'x' }, 'gra', fzf.lsp_code_actions, { desc = 'Code actions' })
  map('n', 'grA', function()
    fzf.lsp_code_actions {
      context = { only = { 'source' }, diagnostics = {} },
      jump1 = false,
    }
  end, { desc = 'Source actions' })
  map('n', 'gri', fzf.lsp_implementations, { desc = 'Implementations' })
  map('n', 'grr', fzf.lsp_references, { desc = 'References' })
  map('n', 'grt', fzf.lsp_typedefs, { desc = 'Type definitions' })
  map('n', 'gd', fzf.lsp_definitions, { desc = 'Definitions' })
  map('n', 'gD', fzf.lsp_declarations, { desc = 'Declarations' })
  map('n', '<leader>xd', fzf.diagnostics_document, { desc = 'Document diagnostics' })
  map('n', '<leader>xD', fzf.diagnostics_workspace, { desc = 'Workspace diagnostics' })

  -- conform
  local prettier = { 'prettierd', 'prettier', stop_after_first = true }
  local conform = require 'conform'
  conform.setup {
    default_format_opts = { lsp_format = 'fallback' },
    formatters_by_ft = {
      javascript = prettier,
      javascriptreact = prettier,
      typescript = prettier,
      typescriptreact = prettier,
      vue = prettier,
      html = prettier,
      css = prettier,
      scss = prettier,
      less = prettier,
      json = prettier,
      jsonc = prettier,
      yaml = prettier,
      markdown = prettier,
      lua = { 'stylua' },
    },
  }
  map({ 'n', 'x' }, '<leader>cf', function()
    conform.format {}
  end, { desc = 'Code format' })

  -- gitsigns
  require('gitsigns').setup {
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'
      local function bmap(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
      end

      bmap('n', '<leader>gr', gitsigns.reset_hunk, 'Reset hunk')
      bmap('x', '<leader>gr', function()
        gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, 'Reset hunk')
      bmap('n', '<leader>gR', gitsigns.reset_buffer, 'Reset buffer')
      bmap('n', '<leader>gb', function()
        gitsigns.blame_line { full = true }
      end, 'Blame line')
      bmap('n', '<leader>gB', gitsigns.blame, 'Blame buffer')
      bmap('n', '<leader>gt', gitsigns.toggle_current_line_blame, 'Toggle line blame')
    end,
  }

  -- neogit
  require('neogit').setup {
    integrations = { fzf_lua = true },
  }
  map('n', '<leader>gg', '<cmd>Neogit<cr>', { desc = 'Show Neogit UI' })

  -- mini.indentscope
  require('mini.indentscope').setup {}

  -- which-key
  require('which-key').setup {
    spec = {
      { '<leader>c', group = 'code', icon = { icon = '', color = 'orange' }, mode = { 'n', 'x' } },
      { '<leader>f', group = 'find', icon = { icon = '', color = 'green' } },
      { '<leader>g', group = 'git', icon = { icon = '', color = 'orange' }, mode = { 'n', 'x' } },
      { '<leader>s', group = 'search', icon = { icon = '', color = 'green' }, mode = { 'n', 'x' } },
      { '<leader>x', group = 'lists', icon = { icon = '', color = 'yellow' } },
      { '<leader>t', group = 'tools', icon = { icon = '', color = 'purple' } },
      { '<leader>y', icon = { icon = '', color = 'yellow' }, mode = { 'n', 'x' } },
      { '<leader>p', icon = { icon = '', color = 'green' }, mode = { 'n', 'x' } },
      { '[', group = 'previous', icon = { icon = '', color = 'blue' } },
      { ']', group = 'next', icon = { icon = '', color = 'blue' } },
      { 'g', group = 'goto', icon = { icon = '', color = 'blue' } },
    },
  }

  -- open-by-http
  require('open-by-http').setup {
    auto_start = false,
  }
end)

--------------------------------------------------------------------------------
--- On-demand
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd({ 'InsertEnter', 'CmdlineEnter' }, {
  once = true,
  callback = function()
    vim.pack.add {
      'https://github.com/rafamadriz/friendly-snippets',
      { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },
    }
    require('blink.cmp').setup {}
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  once = true,
  callback = function()
    vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }
    require('render-markdown').setup {}
  end,
})
