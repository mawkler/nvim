-------------
-- Conform --
-------------
return {
  'stevearc/conform.nvim',
  event = 'BufWritePre',
  config = function()
    local b = vim.b

    local function prettier_formatters()
      -- `stop_after_first` would also stop the formatters in `['*']` from running
      local function prettier_config(bufnr)
        if require('conform').get_formatter_info('prettierd', bufnr).available then
          return { 'prettierd' }
        end
        return { 'prettier' }
      end
      -- JSON is excluded from here since ts_ls does a better job than prettier
      local prettier_filetypes = {
        'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue',
        'css', 'scss', 'less', 'html', 'jsonc', 'yaml', 'graphql',
        'handlebars', 'svelte', 'astro', 'htmlangular',
      }

      local prettier = {}
      for _, filetype in pairs(prettier_filetypes) do
        prettier[filetype] = prettier_config
      end

      return prettier
    end

    local formatters = {
      markdown = { 'rumdl', 'mdsf' },
      json = { 'prettierd', lsp_format = 'never' },
      nix = { 'statix' },
      -- postgres-language-server's formatting conflicts with sqlfluff
      sql = { 'sqlfluff', lsp_format = 'never' },
      ['_'] = { lsp_format = 'first' },
      ['*'] = { 'trim_whitespace', 'trim_newlines', 'keep-sorted' },
    }

    local formatters_by_ft = vim.tbl_extend('force', prettier_formatters(), formatters)

    require('conform').setup({
      formatters_by_ft = formatters_by_ft,
      format_after_save = function()
        if vim.b.format_on_write ~= false then
          return { timeout_ms = 500 }
        end
      end,
      default_format_opts = { lsp_format = 'last' },
      formatters = {
        mdsf = {
          args = { 'format', '--cache', '$FILENAME' },
        },
        statix = {
          command = 'statix',
          args = { 'fix', '$FILENAME' },
          stdin = false,
        },
      },
    })

    vim.keymap.set('n', '<F2>', function()
      b.format_on_write = (not b.format_on_write and b.format_on_write ~= nil)
      local state = b.format_on_write and 'enabled' or 'disabled'
      vim.notify('Format on write ' .. state)
    end, { desc = 'Toggle autoformatting on write' })
  end
}
