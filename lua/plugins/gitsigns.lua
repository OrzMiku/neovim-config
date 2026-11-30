return {
  'lewis6991/gitsigns.nvim',
  cmd = 'Gitsigns',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'

      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, {
          buffer = bufnr,
          desc = desc,
          silent = true,
        })
      end

      map('n', '<leader>gr', gitsigns.reset_hunk, 'Reset hunk')
      map('x', '<leader>gr', function()
        gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, 'Reset hunk')
      map('n', '<leader>gR', gitsigns.reset_buffer, 'Reset buffer')

      map('n', '<leader>gb', function()
        gitsigns.blame_line { full = true }
      end, 'Blame line')
      map('n', '<leader>gB', gitsigns.blame, 'Blame buffer')
      map('n', '<leader>gt', gitsigns.toggle_current_line_blame, 'Toggle line blame')
    end,
  },
}
