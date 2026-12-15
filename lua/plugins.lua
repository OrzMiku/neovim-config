--------------------------------------------------------------------------------
--- Startup
--------------------------------------------------------------------------------
vim.g['chezmoi#use_tmp_buffer'] = true

local treesitter_group = vim.api.nvim_create_augroup('user_treesitter', { clear = true })
vim.api.nvim_create_autocmd('PackChanged', {
  group = treesitter_group,
  pattern = 'nvim-treesitter',
  callback = function(ev)
    -- Must be registered before the first vim.pack.add(), otherwise these events are missed.
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd 'nvim-treesitter'
    end
    vim.cmd 'TSUpdate'
  end,
})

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
  group = treesitter_group,
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    vim.treesitter.start(ev.buf, lang)
    if vim.treesitter.query.get(lang, 'indents') then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

--------------------------------------------------------------------------------
--- Deferred
--------------------------------------------------------------------------------
-- Runs after the first screen is drawn: this is "startup, not blocking", not lazy loading.
vim.schedule(function()
  vim.pack.add {
    'https://github.com/mason-org/mason.nvim',
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/ibhagwan/fzf-lua',
    'https://github.com/stevearc/conform.nvim',
    'https://github.com/lewis6991/gitsigns.nvim',
    'https://github.com/NeogitOrg/neogit',
    'https://github.com/esmuellert/codediff.nvim',
    'https://github.com/nvim-mini/mini.indentscope',
    'https://github.com/nvim-mini/mini.clue',
    'https://github.com/brianhuster/live-preview.nvim',
    'https://github.com/nabekou29/open-by-http.nvim',
    -- Installed at startup so the first InsertEnter / markdown open never clones synchronously.
    'https://github.com/rafamadriz/friendly-snippets',
    { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },
    -- Its plugin/ file self-initializes on rtp add, so the setup below is a no-op repeat.
    'https://github.com/MeanderingProgrammer/render-markdown.nvim',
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
  map('n', '<leader>fh', fzf.helptags, { desc = 'Find help' })
  map('n', '<leader>fk', fzf.keymaps, { desc = 'Find keymaps' })
  map('n', '<leader>f?', fzf.builtin, { desc = 'Find pickers' })
  map('n', '<leader>f.', fzf.resume, { desc = 'Resume last search' })

  map('n', '<leader>sg', fzf.live_grep, { desc = 'Live grep' })
  map('n', '<leader>sb', fzf.blines, { desc = 'Lines in buffer' })
  map('n', '<leader>sw', fzf.grep_cword, { desc = 'Grep word under cursor' })
  map('x', '<leader>sw', function()
    local lines = vim.fn.getregion(vim.fn.getpos 'v', vim.fn.getpos '.', { type = vim.fn.mode() })
    fzf.grep {
      search = table.concat(lines, '\n'),
      rg_glob = false,
      rg_opts = #lines > 1 and '--multiline ' .. fzf.config.globals.grep.rg_opts or nil,
    }
  end, { desc = 'Grep selection' })

  map('n', '<leader>xd', fzf.diagnostics_document, { desc = 'Document diagnostics' })
  map('n', '<leader>xD', fzf.diagnostics_workspace, { desc = 'Workspace diagnostics' })
  map('n', '<leader>xq', fzf.quickfix, { desc = 'Quickfix list' })
  map('n', '<leader>xl', fzf.loclist, { desc = 'Location list' })

  local function map_jump(key, method, command, desc)
    map('n', key, function()
      local clients = vim.lsp.get_clients { bufnr = 0, method = method }
      return #clients > 0 and command or key
    end, { expr = true, desc = desc })
  end

  map_jump('gd', 'textDocument/definition', '<cmd>FzfLua lsp_definitions<cr>', 'Definitions')
  map_jump('gD', 'textDocument/declaration', '<cmd>FzfLua lsp_declarations<cr>', 'Declarations')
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

  vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
      vim.keymap.set('n', 'gO', fzf.lsp_document_symbols, { buffer = ev.buf, desc = 'Document symbols' })
      require('mini.clue').ensure_buf_triggers(ev.buf)
    end,
  })

  -- conform
  local prettier = { 'prettier' }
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
    if vim.fn.mode() == vim.keycode '<C-v>' then
      return vim.notify('Use V to select lines for formatting', vim.log.levels.WARN)
    end
    conform.format {}
  end, { desc = 'Code format' })

  -- gitsigns
  require('gitsigns').setup {
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'
      local function bmap(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
      end

      local function nav_hunk(direction, key)
        return function()
          if vim.wo.diff then
            vim.cmd.normal { key, bang = true }
            return
          end
          gitsigns.nav_hunk(direction)
        end
      end

      bmap('n', '[c', nav_hunk('prev', '[c'), 'Previous hunk')
      bmap('n', ']c', nav_hunk('next', ']c'), 'Next hunk')

      -- CodeDiff can open the file and claim ih before Gitsigns attaches.
      local function bind_hunk_object()
        local current = vim.fn.maparg('ih', 'o', false, true)
        if current.buffer == 1 then
          return current.callback == gitsigns.select_hunk
        end
        bmap({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'Select hunk')
        return true
      end

      if not vim.api.nvim_buf_call(bufnr, bind_hunk_object) then
        vim.api.nvim_create_autocmd('BufEnter', { buffer = bufnr, callback = bind_hunk_object })
      end

      bmap('n', '<leader>gp', gitsigns.preview_hunk, 'Preview hunk')
      bmap('n', '<leader>gs', gitsigns.stage_hunk, 'Stage/unstage hunk')
      bmap('x', '<leader>gs', function()
        gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, 'Stage/unstage selection')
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

      require('mini.clue').ensure_buf_triggers(bufnr)
    end,
  }

  -- neogit
  -- Heavy plugin: setup and open only on first use, so startup never loads it.
  local neogit_ready = false
  map('n', '<leader>gg', function()
    if not neogit_ready then
      require('neogit').setup { integrations = { fzf_lua = true } }
      neogit_ready = true
    end
    require('neogit').open()
  end, { desc = 'Show Neogit UI' })

  -- mini.indentscope
  require('mini.indentscope').setup {}

  -- mini.clue
  local mc = require 'mini.clue'
  mc.setup {
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' },
      { mode = { 'n', 'x' }, keys = 'g' },
      { mode = 'n', keys = '[' },
      { mode = 'n', keys = ']' },
      { mode = 'n', keys = '<C-w>' },
      { mode = { 'n', 'x' }, keys = "'" },
      { mode = { 'n', 'x' }, keys = '`' },
      { mode = { 'n', 'x' }, keys = '"' },
      { mode = { 'i', 'c' }, keys = '<C-r>' },
    },
    clues = {
      mc.gen_clues.g(),
      mc.gen_clues.square_brackets(),
      mc.gen_clues.windows { submode_move = true, submode_navigate = true, submode_resize = true },
      mc.gen_clues.marks(),
      mc.gen_clues.registers(),
      { mode = { 'n', 'x' }, keys = '<Leader>c', desc = 'Code' },
      { mode = 'n', keys = '<Leader>f', desc = 'Find' },
      { mode = { 'n', 'x' }, keys = '<Leader>g', desc = 'Git' },
      { mode = { 'n', 'x' }, keys = '<Leader>s', desc = 'Search' },
      { mode = 'n', keys = '<Leader>x', desc = 'Diagnostics' },
      { mode = 'n', keys = '<Leader>t', desc = 'Tools' },
      { mode = 'n', keys = '<Leader>Y', desc = 'Copy path' },
      { mode = { 'n', 'x' }, keys = 'g', desc = 'Goto' },
      { mode = { 'n', 'x' }, keys = 'gr', desc = 'LSP' },
    },
    window = {
      delay = 150,
      config = {
        width = 'auto',
        anchor = 'SE',
        row = 'auto',
        col = 'auto',
      },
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
    vim.schedule(function()
      require('blink.cmp').setup {}
    end)
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  once = true,
  callback = function()
    vim.schedule(function()
      require('render-markdown').setup {}
    end)
  end,
})
