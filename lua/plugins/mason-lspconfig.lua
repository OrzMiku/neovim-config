return {
  'mason-org/mason-lspconfig.nvim',
  lazy = false,
  dependencies = {
    {
      'mason-org/mason.nvim',
      cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUninstallAll', 'MasonUpdate', 'MasonLog' },
      keys = {
        { '<leader>tm', '<cmd>Mason<cr>', desc = 'Mason' },
      },
      opts = {},
    },
    'neovim/nvim-lspconfig',
  },
  opts = {},
  config = function(_, opts)
    require('mason-lspconfig').setup(opts)
    vim.lsp.enable { 'nixd', 'tsrs' }
  end,
}
