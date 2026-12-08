local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add { gh 'linux-cultist/venv-selector.nvim' }

require('venv-selector').setup {
  options = {
    -- Auto-restore runs before the LSP attaches, so the python LSPs never get the venv (and later selections
    -- of the same venv are no-ops). Restore the cached venv manually with :VenvSelectCached instead.
    cached_venv_automatic_activation = false,
  },
  search = {}, -- custom search definitions
}

vim.keymap.set('n', '<leader>vs', '<cmd>VenvSelect<cr>', { desc = '[V]env [S]elect' })
vim.keymap.set('n', '<leader>vc', '<cmd>VenvSelectCached<cr>', { desc = '[V]env activate [C]ached' })
