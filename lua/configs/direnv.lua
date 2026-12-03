------------
-- Direnv --
------------
return {
  'NotAShelf/direnv.nvim',
  config = function()
    local direnv = require('direnv')

    direnv.setup {
      autoload_direnv = true,
      auto_restart_lsp = true, -- Servers started before direnv loaded keep the old env
      statusline = {
        enabled = true,
        icon = '',
      },
    }

    -- Resession ignores all events while loading a session, so `DirChanged` never fires
    vim.api.nvim_create_autocmd('User', {
      pattern = 'ResessionLoadPost',
      group = vim.api.nvim_create_augroup('DirenvResession', { clear = true }),
      callback = function()
        direnv.refresh_status() -- status cache isn't keyed by cwd
        direnv.check_direnv()
      end,
    })
  end,
}
