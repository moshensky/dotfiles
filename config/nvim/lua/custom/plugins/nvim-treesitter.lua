return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- The `main` branch does not support lazy-loading
  build = ':TSUpdate',
  -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
  config = function()
    -- The only parsers installed automatically. Anything else is opt-in: `:TSInstall <lang>`
    require('nvim-treesitter').install {
      -- Neovim itself: config, help, docs in LSP hovers
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'query',
      'regex',
      'vim',
      'vimdoc',
      -- Work
      'bash',
      'dockerfile',
      'javascript',
      'json',
      'rust',
      'sql',
      'toml',
      'tsx',
      'typescript',
      'typst',
      'yaml',
      -- Occasional
      'c',
      'cpp',
      'diff',
      'html',
      'python',
    }

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        -- No parser installed: leave the buffer to vim's regex highlighting
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end
        vim.treesitter.start(args.buf, lang)

        -- Some languages depend on vim's regex highlighting system (such as Ruby) for indent rules.
        --  If you are experiencing weird indenting issues, give the language the same treatment
        --  as Ruby: regex highlighting on, treesitter indent off.
        if lang == 'ruby' then
          vim.bo[args.buf].syntax = 'ON'
        elseif vim.treesitter.query.get(lang, 'indents') then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
  -- There are additional nvim-treesitter modules that you can use to interact
  -- with nvim-treesitter. You should go explore a few and see what interests you:
  --
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
}
