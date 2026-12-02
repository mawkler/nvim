----------------
-- Treesitter --
----------------
return {
  'nvim-treesitter/nvim-treesitter',
  dependencies = 'RRethy/nvim-treesitter-endwise',
  build = ':TSUpdate',
  lazy = false,
  enabled = not vim.g.vscode,
  config = function()
    local parsers = require('configs.treesitter.parsers')

    -- Install parsers
    require('nvim-treesitter').install(parsers)

    -- The treesitter jsonc parser was removed (2026-04-21) and nvim-treesitter
    -- maps jsonc to the json parser, which doesn't support trailing commas.
    -- json5 supports both comments and trailing commas. Keep the jsonc
    -- filetype though, since jsonls only allows comments for that languageId.
    vim.treesitter.language.register('json5', 'jsonc')

    -- Syntax highlighting
    vim.api.nvim_create_autocmd('FileType', {
      pattern = vim.list_extend({ 'jsonc' }, parsers),
      callback = function() vim.treesitter.start() end,
    })

    -- Indentation (experimental)
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
}
