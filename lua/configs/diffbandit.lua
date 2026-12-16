----------------
-- Diffbandit --
----------------
local next_hunk = ']g'
local prev_hunk = '[g'

return {
  'CoreyKaylor/diffbandit.nvim',
  build = ':DiffBandit native install',
  cmd = { 'DiffBandit', 'DiffBanditLaunch' },
  keys = {
    { '<leader>gd', '<cmd>DiffBandit git<CR>',     desc = 'DiffBandit: current change' },
    { '<leader>g-', '<cmd>DiffBandit show @-<CR>', desc = 'DiffBandit: previous change' },
    { '<leader>gH', '<cmd>DiffBandit log<CR>',     desc = 'DiffBandit: log' },
    { '<leader>gD', ':DiffBandit compare ',        desc = 'DiffBandit: compare two revisions' },
    {
      '<leader>gfh',
      function()
        vim.cmd.DiffBandit({ args = { 'log', vim.fn.expand('%') } })
      end,
      desc = "DiffBandit: current file's history"
    },
  },
  opts = {
    navigation = {
      close_key = '<C-c>',
      -- Open files with `gf` in a tab that closes once it's left
      open_file_cmd = [[tabedit +doautocmd\ User\ DiffBanditTempTab]],
      hunk_keys = {
        next = next_hunk,
        prev = prev_hunk,
      },
      -- Keep `[d`/`]d` for diagnostics
      document_keys = {
        top = false,
        bottom = false,
      },
    },
    actions = {
      keys = {
        toggle_stage = '<leader>ghs',
      },
    },
    git = {
      file_keys = {
        next = '<C-j>',
        prev = '<C-k>',
      },
      panel = {
        keys = {
          toggle_panel = '`',
          focus_panel = '~',
        },
      },
    },
    merge = {
      keys = {
        toggle_panel = '`',
        focus_panel = '~',
        next_conflict = next_hunk,
        prev_conflict = prev_hunk,
      },
    },
    ui = {
      -- Neovide doesn't support Kitty graphics yet
      connector_renderer = vim.fn.exists('g:neovide') == 1 and 'cells' or nil,
      theme = {
        -- Use the colorscheme's diff colors even if they're subtle
        min_background_delta = 0,
      },
    },
  },
  config = function(_, opts)
    require('diffbandit').setup(opts)

    -- Jumping past the last/first hunk goes straight to the next/previous
    -- changed file, instead of notifying and waiting for a second jump
    local Session = require('diffbandit.session')
    local confirm_file_boundary = Session.confirm_file_boundary
    function Session:confirm_file_boundary(direction)
      self.pending_file_boundary = { direction = direction, file_index = self.file_queue_index or 1 }
      return confirm_file_boundary(self, direction)
    end

    vim.api.nvim_create_autocmd('User', {
      pattern = 'DiffBanditTempTab',
      callback = function()
        local tab = vim.api.nvim_get_current_tabpage()
        vim.api.nvim_create_autocmd('TabLeave', {
          once = true,
          callback = function()
            -- Closing a tab inside TabLeave isn't allowed, so defer it
            vim.schedule(function()
              if vim.api.nvim_tabpage_is_valid(tab) then
                vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(tab))
              end
            end)
          end,
        })
      end,
    })
  end,
}
