local prettier = { 'prettierd', 'prettier', stop_after_first = true }

return {
  'stevearc/conform.nvim',
  cmd = 'ConformInfo',
  opts = {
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
  },
  keys = {
    {
      '<leader>cf',
      function()
        require('conform').format {}
      end,
      mode = { 'n', 'x' },
      desc = 'Code format',
    },
  },
}
