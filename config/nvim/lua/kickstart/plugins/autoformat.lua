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

    -- The project decides: whichever of these it has a config for runs, otherwise the language server formats.
    --  With both configured, oxfmt wins, except for stylesheets and templates.
    local web = { 'oxfmt', 'prettier', stop_after_first = true }
    local templates = { 'prettier', 'oxfmt', stop_after_first = true }

    return {
      notify_on_error = false,
      -- A project formatter without its config file is skipped on purpose
      notify_no_formatters = false,
      format_on_save = function(bufnr)
        -- Committed migrations are frozen by their checksum, so SQL is only formatted on request (<leader>f)
        if vim.bo[bufnr].filetype == 'sql' then
          return
        end
        -- Filetypes without a formatter below are formatted by their language server
        return { timeout_ms = 500, lsp_format = 'fallback' }
      end,
      formatters_by_ft = {
        css = templates,
        html = templates,
        htmldjango = { 'prettier' },
        javascript = web,
        javascriptreact = web,
        json = web,
        jsonc = web,
        lua = { 'stylua' },
        markdown = web,
        rust = { lsp_format = 'prefer' }, -- rust-analyzer runs rustfmt with the crate's edition
        sh = { 'shfmt' },
        sql = { 'pg_format' },
        toml = { 'taplo', 'oxfmt', stop_after_first = true },
        typescript = web,
        typescriptreact = web,
        typst = { 'typstyle' }, -- The command line tool rather than the copy bundled with the language server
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
        taplo = { cwd = root_file { '.taplo.toml', 'taplo.toml' }, require_cwd = true },
      },
    }
  end,
}
