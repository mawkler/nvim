----------
-- JJUI --
----------
return {
  'HotThoughts/jjui.nvim',
  cmd = {
    'JJUI',
    'JJUICurrentFile',
    'JJUIFilter',
    'JJUIFilterCurrentFile',
    'JJConfig',
  },
  keys = {
    { '<leader>jj', '<cmd>JJUI<CR>',                  desc = 'JJUI' },
    { '<leader>jc', '<cmd>JJUICurrentFile<CR>',       desc = 'JJUI (current file\'s repo)' },
    { '<leader>jl', '<cmd>JJUIFilter<CR>',            desc = 'JJUI log' },
    { '<leader>jf', '<cmd>JJUIFilterCurrentFile<CR>', desc = 'JJUI log (current file)' },
  },
  opts = {},
}
