-- External tools, installed by Mason into Neovim's data directory. `:Mason` shows their status.
return {
  {
    'mason-org/mason.nvim',
    opts = {
      ui = {
        icons = {
          package_installed = '✓',
          package_pending = '➜',
          package_uninstalled = '✗',
        },
        width = 1.0,
        height = 1.0,
      },
    },
  },
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = { 'mason-org/mason.nvim' },
    opts = {
      -- Everything the config uses. Names are Mason package names
      ensure_installed = {
        -- Language servers, enabled in `lsp.lua`
        'bash-language-server',
        'docker-compose-language-service',
        'dockerfile-language-server',
        'json-lsp',
        'lua-language-server',
        'oxlint',
        'postgres-language-server',
        'terraform-ls',
        'tinymist',
        'typescript-language-server',
        'yaml-language-server',
        -- Formatters, used in `autoformat.lua`
        'oxfmt',
        'shfmt',
        'stylua',
        -- Linters, used in `lint.lua`
        'cspell',
        'markdownlint',
        'shellcheck',
      },
    },
  },
}
