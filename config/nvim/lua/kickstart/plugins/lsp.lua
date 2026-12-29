-- Language servers run on Neovim's built-in client (`:help lsp`).
--  Binaries are installed by Mason (see `tools.lua`), their definitions come from nvim-lspconfig.
return {
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load Awesome WM types when the `awesome` word is found
        { path = '/usr/share/awesome/lib', words = { 'awesome' } },
      },
    },
  },
  {
    -- Server definitions: command, filetypes and root markers of each server
    'neovim/nvim-lspconfig',
    dependencies = {
      'mason-org/mason.nvim', -- Puts the installed servers on PATH
      { 'j-hui/fidget.nvim', opts = {} }, -- Useful status updates for LSP
    },
    config = function()
      --  This function gets run when an LSP attaches to a particular buffer.
      --  Neovim's own keymaps cover the rest, see `:help lsp-defaults`:
      --    grn rename, gra code action, grr references, gri implementation,
      --    grt type definition, gO document symbols, K hover, <C-s> signature help (insert mode)
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Jump to the definition of the word under your cursor. To jump back, press <C-t>.
          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- Fuzzy find all the symbols in your current workspace.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

          local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

          -- Accepting a completion applies its snippet and edits such as auto-imports
          if client:supports_method(vim.lsp.protocol.Methods.textDocument_completion, event.buf) then
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
          end

          -- Highlight references of the word under your cursor when it rests there for a little while.
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          if client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          -- Toggle inlay hints, if the language server supports them.
          -- This may be unwanted, since they displace some of your code
          if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Change diagnostic symbols in the sign column (gutter)
      if vim.g.have_nerd_font then
        vim.diagnostic.config {
          signs = {
            text = {
              [vim.diagnostic.severity.ERROR] = '',
              [vim.diagnostic.severity.WARN] = '',
              [vim.diagnostic.severity.HINT] = '',
              [vim.diagnostic.severity.INFO] = '',
            },
          },
        }
      end

      -- Per-server overrides on top of the nvim-lspconfig definitions, see `:help lsp-config`
      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            completion = { callSnippet = 'Replace' },
            -- Globals of the Awesome WM config
            diagnostics = { globals = { 'awesome', 'client', 'root' } },
          },
        },
      })

      -- Start in any repository, not only next to a `postgres-language-server.jsonc`.
      --  Completion and type checks need a database connection configured in that file.
      vim.lsp.config('postgres_lsp', {
        root_markers = { 'postgres-language-server.jsonc', '.git' },
      })

      -- rust-analyzer comes from rustup, so that it matches the toolchain
      vim.lsp.config('rust_analyzer', {
        cmd = { 'rustup', 'run', 'stable', 'rust-analyzer' },
        settings = {
          ['rust-analyzer'] = {
            procMacro = {
              enable = true,
              attributes = {
                enable = true,
              },
            },
            cargo = {
              buildScripts = {
                enable = true,
              },
              features = 'all',
            },
            check = {
              command = 'clippy',
            },
            diagnostics = {
              experimental = {
                enable = true,
              },
            },
          },
        },
      })

      vim.lsp.enable {
        'bashls',
        'docker_compose_language_service',
        'dockerls',
        'jsonls',
        'lua_ls',
        'oxlint',
        'postgres_lsp',
        'rust_analyzer',
        'terraformls',
        'tinymist',
        'ts_ls',
        'yamlls',
      }
    end,
  },
}
