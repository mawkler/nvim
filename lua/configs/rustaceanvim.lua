------------------
-- Rustaceanvim --
------------------
return {
  'mrcjkb/rustaceanvim',
  lazy = false, -- rustaceanvim already does lazy loading
  version = '*',
  config = function()
    local settings = {
      check = {
        ignore = { 'dead_code', 'unused_variables' },
      },
      assist = {
        preferSelf = true,
      },
      references = {
        excludeImports = true,
      },
      workspace = {
        symbol = {
          search = {
            excludeImports = true,
          },
        },
      },
      completion = {
        snippets = {
          custom = {
            ['thread spawn'] = {
              prefix = { 'spawn' },
              body = {
                'thread::spawn(move || {',
                '\t$0',
                '});',
              },
              description = 'Insert a thread::spawn call',
              requires = 'std::thread',
              scope = 'expr',
            },
          },
        },
      },
    }

    -- Nice to have when not in a huge workspace
    if vim.uv.os_gethostname() ~= 'framework13-df' then
      local less_performant_settings = {
        check = {
          command = 'clippy', -- Add clippy lints for Rust.
          extraArgs = { '--no-deps' },
        },
        cargo = {
          features = 'all',
        },
      }

      settings = vim.tbl_deep_extend('force', settings, less_performant_settings)
    end

    vim.g.rustaceanvim = {
      server = {
        on_attach = function(_, bufnr)
          local map = require('utils').local_map(bufnr)

          map('n', '<leader>le', '<cmd>RustLsp explainError<CR>',     'Explain error')
          map('n', '<leader>lj', '<cmd>RustLsp moveItem down<CR>',    'Move item down')
          map('n', '<leader>lk', '<cmd>RustLsp moveItem up<CR>',      'Move item up')
          map('n', '<leader>dd', '<cmd>RustLsp debug<CR>',            'Debug item under cursor')
          map('n', '<leader>dD', '<cmd>RustLsp debuggables<CR>',      'List debuggables')
          map('n', '<leader>dl', '<cmd>RustLsp! debuggables<CR>',     'Debug latest')
          map('n', '<leader>ld', '<cmd>RustLsp renderDiagnostic<CR>', 'Render idiagnostics')
          map('n', '<leader>lm', '<cmd>RustLsp expandMacro<CR>',      'Expand macro')
          map('n', '<leader>lr', '<cmd>RustLsp run<CR>',              'Run')
          map('n', '<leader>lR', '<cmd>RustLsp! run<CR>',             'Rerun latest run')

          map('n', '<leader>lc',      '<cmd>RustLsp openCargo<CR>',       'Go to Cargo.toml')
          map('n', '<C-w><leader>lc', '<C-w>v<cmd>RustLsp openCargo<CR>', 'Go to Cargo.toml (new window)')
          map('n', '<leader>lC',      '<cmd>edit Cargo.toml<CR>',         'Go to Cargo.toml (workspace root)')
        end,
        settings = {
          ['rust-analyzer'] = settings,
        },
      }
    }
  end
}
