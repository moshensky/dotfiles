-- Preview Markdown in the browser, Mermaid diagrams included. Updates as you type and follows the cursor.
--  Pure Lua: the page is served by Neovim itself, so it works the same inside tmux.
--  The page loads Mermaid and its other libraries from a CDN, so it needs a network connection.
return {
  'selimacerbas/mdkite.nvim',
  -- The HTTP server. Marked lazy, or it loads at startup and prints a notice on every exit
  dependencies = { { 'selimacerbas/kitehost.nvim', lazy = true } },
  cmd = 'MdKite',
  keys = {
    { '<leader>tp', '<cmd>MdKite toggle<cr>', desc = '[T]oggle [P]review in browser' },
  },
  opts = {},
}
