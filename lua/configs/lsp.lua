---------------
-- LSP stuff --
---------------
return {
  'neovim/nvim-lspconfig',
  dependencies = {
    'mason-org/mason.nvim',           -- For installing LSP servers
    'mason-org/mason-lspconfig.nvim', -- Integration with nvim-lspconfig
    'b0o/schemastore.nvim',           -- YAML/JSON schemas
  },
  config = function()
    local api, lsp = vim.api, vim.lsp
    local utils = require('utils')
    local map = utils.local_map(0)

    local eslint_on_attach = lsp.config.eslint.on_attach
    ---------------------------
    -- Server configurations --
    ---------------------------
    local server_configs = {
      -- Lua --
      lua_ls = {
        settings = {
          Lua = {
            completion = {
              callSnippet = 'Replace',
              autoRequire = true,
            },
            format = {
              enable = true,
              defaultConfig = {
                indent_style = 'space',
                indent_size = '2',
                max_line_length = '100',
                trailing_table_separator = 'smart',
              },
            },
            diagnostics = {
              globals = { 'vim', 'it', 'describe', 'before_each', 'are' },
            },
            hint = {
              enable = true,
              arrayIndex = 'Disable',
            },
            workspace = {
              checkThirdParty = false,
            },
            telemetry = {
              enable = false,
            },
          }
        },
        on_attach = function()
          map('n', '<leader>lt', '<Plug>PlenaryTestFile', "Run file's plenary tests")
        end
      },
      -- YAML --
      yamlls = {
        -- Lazy-load schemastore when needed
        on_new_config = function(config)
          config.settings.yaml.schemas = vim.tbl_deep_extend(
            'force',
            config.settings.yaml.schemas or {},
            require('schemastore').yaml.schemas()
          )
        end,
        settings = {
          redhat = {
            telemetry = { enabled = false },
          },
          yaml = {
            schemaStore = {
              -- Disable built-in schemaStore to use schemas from SchemaStore.nvim
              enable = false,
              url = '',
            },
            customTags = {
              -- AWS CloudFormation tags
              '!Equals sequence', '!FindInMap sequence', '!GetAtt', '!GetAZs',
              '!ImportValue', '!Join sequence', '!Ref', '!Select sequence',
              '!Split sequence', '!Sub', '!Or sequence'
            },
          }
        },
      },
      -- Eslint --
      eslint = {
        on_attach = function(client, bufnr)
          if not eslint_on_attach then return end

          eslint_on_attach(client, bufnr)

          api.nvim_create_autocmd('BufWritePre', {
            buffer = bufnr,
            command = 'LspEslintFixAll',
          })
        end,
      },
      -- TypeScript (TypeScript 7's built-in language server) --
      tsc = {
        on_attach = function(client, bufnr)
          local buf_map = utils.local_map(bufnr)

          -- Disable formatting (use prettier instead, see `conform.lua`)
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false

          ---@param kind string
          local function source_action(kind)
            return function()
              lsp.buf.code_action({
                apply = true,
                context = { only = { kind }, diagnostics = {} },
                filter = function(_, client_id) return client_id == client.id end,
              })
            end
          end

          local function spread(char)
            return function()
              utils.feedkeys('siw' .. char .. '%' .. 'i...<Esc>Ea, ', 'm')
            end
          end

          local organize_imports = source_action('source.organizeImports')
          local fix_all = source_action('source.fixAll')
          local remove_unused_imports = source_action('source.removeUnusedImports')

          -- TypeScript 7 has no "add missing imports" action, but its "fix all" adds them
          buf_map('n', '<leader>lo', organize_imports,                    'LSP Organize imports')
          buf_map('n', '<leader>li', fix_all,                             'LSP add missing imports')
          buf_map('n', '<leader>lf', fix_all,                             'LSP fix all errors')
          buf_map('n', '<leader>lu', remove_unused_imports,               'LSP remove unused imports')
          buf_map('n', '<leader>lc', function() require('tsc').run() end, 'Type check project')
          buf_map('n', '<leader>ls', spread('{'), {
            remap = true,
            buffer = bufnr,
            desc = 'Spread object under cursor'
          })
          buf_map('n', '<leader>lS', spread('['), {
            remap = true,
            buffer = bufnr,
            desc = 'Spread array under cursor'
          })

          -- Pretty errors
          buf_map('n', '<leader>E', '<cmd>fclose!<CR><cmd>PrettyTsError<CR>', 'Show TS error')
          buf_map('n', '<leader>le', function()
            require('pretty-ts-errors').open_all_errors()
          end, 'Show all TS errors')
        end,
      },
      -- Bash/Zsh --
      bashls = {
        settings = {
          bashIde = {
            shfmt = {
              spaceRedirects = true, -- Allow space after `>` symbols
            },
          },
        },
      },
      -- Json --
      jsonls = {
        settings = {
          json = {
            schemas = vim.list_extend({
              -- jsonls only allows trailing commas in jsonc if the schema does.
              -- shortcut: only *.jsonc, add other jsonc files' patterns if they warn
              { fileMatch = { '*.jsonc' }, schema = { allowTrailingCommas = true } },
            }, require('schemastore').json.schemas()),
            validate = { enable = true },
          },
        },
      },
      tinymist = {
        on_attach = function()
          map('n', '<leader>lw', '<cmd>TypstWatch<CR>', 'Watch file')
        end,
        settings = {
          formatterMode = 'typstyle',
          exportPdf = 'onType',
        }
      },
      -- Typos --
      typos_lsp = {
        on_attach = function(client, _)
          -- Disabled for Markdown, use Harper instead
          local disabled_filetypes = vim.iter({ 'markdown', 'NvimTree', 'help' })
          if disabled_filetypes:find(vim.bo.filetype) ~= nil then
            -- Force-shutdown seems to be necessary for some reason
            client:stop(true)
          end
        end,
        init_options = {
          diagnosticSeverity = 'hint',
          -- Fixes issue where config is ignored when opening a file with
          -- Telescope from some other directory
          config = vim.env.HOME .. '/.typos.toml',
        }
      },
      -- Python --
      pylsp = {
        settings = {
          pylsp = {
            plugins = {
              -- Disable formatting diagnostics (that's what formatters are for)
              pylint = { enabled = false },
              pycodestyle = { enabled = false },
            }
          }
        },
      },
      -- Harper --
      harper_ls = {
        filetypes = { 'markdown', 'text' },
        settings = {
          ['harper-ls'] = {
            linters = {
              UseTitleCase = false,
            },
          },
        },
      },
      roc_ls = {},
      fish_lsp = {},
      just = {},
      tombi = {},
    }

    -- Doesn't exist in Mason yet
    lsp.config.nixd = {
      settings = {
        nixd = {
          formatting = {
            command = { 'nixfmt' },
          },
        },
      },
    }
    lsp.config.nil_ls = {
      on_attach = function(client, _)
        -- These are already covered by nixd
        local disabled_capabilities = {
          'definitionProvider',
          'referencesProvider',
          'implementationProvider',
          'diagnosticProvider',
          'completionProvider',
          'hoverProvider',
          'documentFormattingProvider',
          'renameProvider',
        }
        for _, capability in ipairs(disabled_capabilities) do
          client.server_capabilities[capability] = false
        end

        -- Diagnostics have to be disabled on the client side
        client.handlers['textDocument/publishDiagnostics'] = function(...)
          local result = select(2, ...)
          result.diagnostics = {}
        end
      end
    }

    -- These have their own plugins that enable them
    local special_server_configs = { 'zk', 'rust_analyzer', 'gopls', 'nextls', 'elixirls' }

    -----------------------
    -- Configure servers --
    -----------------------
    local capabilities = lsp.protocol.make_client_capabilities()
    -- Enable folding (required by ufo.nvim)
    capabilities.textDocument.foldingRange = {
      dynamicRegistration = false,
      lineFoldingOnly = true
    }

    for server_name, config in pairs(server_configs) do
      config.capabilities = vim.tbl_deep_extend(
        'keep',
        config.capabilities or {},
        capabilities
      )

      lsp.config(server_name, config)
    end

    local ensure_installed = vim.list_extend(
      vim.tbl_keys(server_configs),
      special_server_configs
    )

    require('mason-lspconfig').setup({
      ensure_installed = not utils.is_nixos() and ensure_installed or {},
      -- TODO: perhaps this can be removed to only use the chunk below
      automatic_enable = {
        -- Mason may still have `ts_ls` installed from when typescript-tools.nvim
        -- needed it, but `tsc` replaces it
        exclude = vim.list_extend({ 'ts_ls' }, special_server_configs),
      },
    })

    -- If we're on NixOS masons `automatic_enable` doesn't work
    if utils.is_nixos() then
      for server, _ in pairs(server_configs) do
        assert(type(server) == 'string')
        lsp.enable(server)
      end

      lsp.enable({ 'nixd', 'nil_ls' })
    end

    -- Toggle Harper
    vim.keymap.set('n', '<leader>ls', function()
      local enable = not lsp.is_enabled('harper_ls')
      lsp.enable('harper_ls', enable)

      vim.notify('Harper ' .. (enable and 'enabled' or 'disabled'))
    end, { desc = 'Toggle Harper grammar checker' })

    -------------
    -- Keymaps --
    -------------
    --- Telescope's generic sorter, but ranking Rust tests (in a `tests`/`benches` directory, or under an attribute
    --- like `#[test]` or `#[cfg(test)]`) below everything else
    local function tests_last_sorter(opts)
      local files = {} ---@type table<string, { root: TSNode, source: string }>

      local function is_test(filename, row, col)
        if not filename:match('%.rs$') then return false end
        if filename:match('/tests/') or filename:match('/benches/') or filename:match('/tests%.rs$') then
          return true
        end

        local file = files[filename]
        if not file then
          local bufnr = vim.fn.bufnr(filename)
          local lines = api.nvim_buf_is_loaded(bufnr) and api.nvim_buf_get_lines(bufnr, 0, -1, false)
              or vim.fn.readfile(filename)
          local source = table.concat(lines, '\n')
          file = { root = vim.treesitter.get_string_parser(source, 'rust'):parse()[1]:root(), source = source }
          files[filename] = file
        end

        local node = file.root:named_descendant_for_range(row, col, row, col)
        while node do
          -- Attributes are the preceding siblings of the item they're on
          local sibling = node:prev_named_sibling()
          while sibling and (sibling:type() == 'attribute_item' or sibling:type():match('comment$')) do
            -- shortcut: substring match also hits e.g. `#[cfg(feature = "latest")]`, tighten it if that bites
            if sibling:type() == 'attribute_item'
                and vim.treesitter.get_node_text(sibling, file.source):match('test') then
              return true
            end
            sibling = sibling:prev_named_sibling()
          end
          node = node:parent()
        end
        return false
      end

      local sorter = require('telescope.config').values.generic_sorter(opts)
      local score = sorter.scoring_function
      sorter.scoring_function = function(self, prompt, line, entry, ...)
        local result = score(self, prompt, line, entry, ...)
        -- Scores are at most 1 (lower is better) and -1 means filtered out
        if result >= 0 and is_test(entry.filename, entry.lnum - 1, entry.col - 1) then
          return result + 1
        end
        return result
      end
      return sorter
    end

    ---@param picker "references" | "incoming_calls"
    ---@param jump_type? "tab" | "tab drop" | "split" | "vsplit" | "never"
    local function lsp_references(picker, jump_type)
      return function()
        utils.clear_lsp_references()

        local opts = { include_declaration = false, jump_type = jump_type }
        opts.sorter = tests_last_sorter(opts)
        require('telescope.builtin')['lsp_' .. picker](opts)

        local document_highlight = 'textDocument/documentHighlight'
        if #lsp.get_clients({ method = document_highlight }) > 0 then
          lsp.buf.document_highlight()
        end
      end
    end

    local function map_vsplit(lhs, fn, description)
      vim.keymap.set('n', lhs, function()
        require('telescope.builtin')[fn]({ jump_type = 'vsplit' })
      end, { desc = description })
    end

    local function attach_keymaps()
      local telescope = require('telescope.builtin')
      local nx = { 'n', 'x' }
      local is = { 'i', 's' }

      map('n', 'gd',         telescope.lsp_definitions,               'LSP definitions')
      map('n', 'gD',         telescope.lsp_type_definitions,          'LSP type definitions')
      map('n', 'gi',         telescope.lsp_implementations,           'LSP implementations')
      map('n', '<leader>ts', telescope.lsp_document_symbols,          'LSP document symbols')
      map('n', '<leader>tS', telescope.lsp_workspace_symbols,         'LSP workspace symbols')
      map('n', '<leader>tw', telescope.lsp_dynamic_workspace_symbols, 'LSP dynamic workspace symbols')

      map('n', 'gr',      lsp_references('references'),           'LSP references')
      map('n', '<C-w>gr', lsp_references('references', 'vsplit'), 'LSP references (in new window if only one match)')
      map('n', 'gR',      lsp_references('incoming_calls'),       'LSP incoming calls')

      map('n', 'gs',        lsp.buf.signature_help, 'LSP signature help')
      map(is,  '<M-s>',     lsp.buf.signature_help, 'LSP signature help')
      map(nx,  '<leader>r', lsp.buf.rename,         'LSP rename')
      map(nx,  '<leader>A', lsp.codelens.run,       'LSP code lens')

      map('n', '<leader>e', function() vim.diagnostic.open_float({ border = 'single' }) end,
        'Diagnostic open float')

      local function diagnostic_jump(count, severity)
        local float = { border = 'rounded' }
        return function()
          vim.diagnostic.jump({ count = count, severity = severity, float = float })
        end
      end

      local nxo = { 'n', 'x', 'o' }
      local severity = vim.diagnostic.severity
      local error, warn, info, hint = severity.ERROR, severity.WARN, severity.INFO, severity.HINT

      map(nxo, ']d', diagnostic_jump(1),  { desc = 'Next diagnostic' })
      map(nxo, '[d', diagnostic_jump(-1), { desc = 'Previous diagnostic' })

      map(nxo, ']e', diagnostic_jump(1, error),  { desc = 'Next error' })
      map(nxo, '[e', diagnostic_jump(-1, error), { desc = 'Previous error' })

      map(nxo, ']w', diagnostic_jump(1, warn),  { desc = 'Next warning' })
      map(nxo, '[w', diagnostic_jump(-1, warn), { desc = 'Previous warning' })

      map(nxo, ']i', diagnostic_jump(1, info), { desc = 'Next info' })
      map(nxo, '[i', diagnostic_jump(1, info), { desc = 'Previous info' })

      map(nxo, ']h', diagnostic_jump(1, hint),  { desc = 'Next hint' })
      map(nxo, '[h', diagnostic_jump(-1, hint), { desc = 'Previous hint' })

      map_vsplit('<C-w>gd', 'lsp_definitions')
      map_vsplit('<C-w>gi', 'lsp_implementations')
      map_vsplit('<C-w>gD', 'lsp_type_definitions')

      map('n', '<leader>lq', '<cmd>LspStop<CR>', { desc = 'Stop LSP server' })
    end

    ---------------------------
    -- Default LSP on_attach --
    ---------------------------
    local augroup = api.nvim_create_augroup('LSP', { clear = true })
    api.nvim_create_autocmd('LspAttach', {
      group = augroup,
      desc = 'Default LSP on_attach',
      callback = function(event)
        local client = lsp.get_client_by_id(event.data.client_id)
        if not client then return end

        -- Keymaps
        attach_keymaps()

        map('n', '<leader>lh', function()
          local all_enabled = lsp.inlay_hint.is_enabled() and lsp.codelens.is_enabled()

          if client.server_capabilities.inlayHintProvider then
            lsp.inlay_hint.enable(not all_enabled)
          end

          if client.server_capabilities.codeLensProvider then
            lsp.codelens.enable(not all_enabled)
          end
        end, 'Toggle LSP inlay hints and codelens')

        -- Use virtual color highlighting instead of highlighting the entire hex string
        lsp.document_color.enable(true, nil, { style = 'virtual' })

        -- This has to be called from LspAttach event for some reason, not sure why
        vim.diagnostic.config({
          signs = false,
          virtual_text = {
            spacing = 4,
            prefix = function(diagnostic, _, _)
              local icon = require('configs.diagnostics').get_icon(diagnostic.severity)
              return ' ' .. icon
            end,
          }
        })
      end
    })

    -- Progress indicator
    vim.api.nvim_create_autocmd('LspProgress', {
      callback = function(event)
        local value = event.data.params.value
        vim.api.nvim_echo({ { value.message or 'done' } }, false, {
          id = 'lsp.' .. event.data.params.token,
          kind = 'progress',
          source = 'vim.lsp',
          title = value.title,
          status = value.kind ~= 'end' and 'running' or 'success',
          percent = value.percentage,
        })
      end,
    })
  end
}
