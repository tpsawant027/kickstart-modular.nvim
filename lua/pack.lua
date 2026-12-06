-- [[ Intro to `vim.pack` ]]
-- `vim.pack` is a new plugin manager built into Neovim,
--  which provides a Lua interface for installing and managing plugins.
--
--  See `:help vim.pack`, `:help vim.pack-examples` or the
--  excellent blog post from the creator of vim.pack and mini.nvim:
--  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
--
--  Custom commands (defined at the bottom of this file):
--    :PackUpdate [names...]  update all or specific plugins
--    :PackPreview            dry run, apply nothing
--    :PackSync            sync to nvim-pack-lock.json versions
--    :PackList               list installed plugins
--
--
--  Throughout the rest of the config there will be examples
--  of how to install and configure plugins using `vim.pack`.
--
--  In this section we set up some autocommands to run build
--  steps for certain plugins after they are installed or updated.

local function run_build(name, cmd, cwd)
  local result = vim.system(cmd, { cwd = cwd }):wait()
  if result.code ~= 0 then
    local stderr = result.stderr or ''
    local stdout = result.stdout or ''
    local output = stderr ~= '' and stderr or stdout
    if output == '' then output = 'No output from build command.' end
    vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
  end
end

-- This autocommand runs after a plugin is installed or updated and
--  runs the appropriate build command for that plugin if necessary.
--
-- See `:help vim.pack-events`
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name = ev.data.spec.name
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end

    if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
      run_build(name, { 'make' }, ev.data.path)
      return
    end

    if name == 'LuaSnip' then
      if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
      return
    end

    if name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
      return
    end
  end,
})

-- [[ User commands for managing plugins ]]
local function plugin_names() return vim.tbl_map(function(p) return p.spec.name end, vim.pack.get()) end

-- :PackUpdate [names...]  Update all plugins, or only the given ones.
vim.api.nvim_create_user_command('PackUpdate', function(opts) vim.pack.update(#opts.fargs > 0 and opts.fargs or nil) end, {
  nargs = '*',
  complete = plugin_names,
  desc = 'Update plugins (all, or the given names)',
})

-- :PackPreview  Show the confirmation buffer without applying (dry run).
vim.api.nvim_create_user_command('PackPreview', function() vim.pack.update(nil, { dry = true }) end, {
  desc = 'Preview plugin updates without applying',
})

-- :PackSync  Sync plugins to the versions in nvim-pack-lock.json.
vim.api.nvim_create_user_command('PackSync', function() vim.pack.update(nil, { target = 'lockfile' }) end, {
  desc = 'Sync plugins to lockfile versions',
})

-- :PackList  Print installed plugins with their revisions.
vim.api.nvim_create_user_command('PackList', function()
  for _, p in ipairs(vim.pack.get()) do
    print(('%s %s %s'):format(p.active and '*' or ' ', p.spec.name, p.rev:sub(1, 8)))
  end
end, { desc = 'List installed plugins' })

-- vim: ts=2 sts=2 sw=2 et
