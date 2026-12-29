return { -- Autoformat
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  opts = function()
    local root_file = require('conform.util').root_file

    -- The project decides: whichever of these it has a config for runs, otherwise the language server formats
    local web = { 'oxfmt', 'prettier', stop_after_first = true }

    return {
      notify_on_error = false,
      -- Filetypes without a formatter below are formatted by their language server
      format_on_save = { timeout_ms = 500, lsp_format = 'fallback' },
      formatters_by_ft = {
        css = web,
        html = web,
        javascript = web,
        javascriptreact = web,
        json = web,
        jsonc = web,
        lua = { 'stylua' },
        markdown = web,
        rust = { lsp_format = 'prefer' }, -- rust-analyzer runs rustfmt with the crate's edition
        sh = { 'shfmt' },
        sql = { 'pg_format' },
        toml = { 'oxfmt' },
        typescript = web,
        typescriptreact = web,
        yaml = web,
      },
      formatters = {
        shfmt = {
          prepend_args = { '-i', '4' },
        },
        -- Project formatters only run inside a project that has their config file
        oxfmt = {
          cwd = root_file { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts', 'oxfmt.config.mts' },
          require_cwd = true,
        },
        prettier = { require_cwd = true },
        pg_format = { cwd = root_file { '.pg_format' }, require_cwd = true },
      },
    }
  end,
}
