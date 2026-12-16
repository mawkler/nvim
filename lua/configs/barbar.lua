------------
-- Barbar --
------------
return {
  'romgrk/barbar.nvim',
  dependencies = 'nvim-tree/nvim-web-devicons',
  config = function()
    local map = require('utils').map

    require('barbar').setup({
      no_name_title = '[No Name]',
      insert_at_end = true,
      exclude_name = { '[dap-repl]' },
      exclude_ft = { 'qf', 'rest_nvim_result' },
      maximum_length = 60,
      hide = { extensions = true },
      icons = {
        button = false,
        pinned = { filename = true, button = '' },
      },
    })

    -- barbar runs `:redrawtabline` on every tabline change, which flushes the
    -- screen immediately, even in the middle of other plugins' window/tab
    -- changes. That shows half-built layouts, e.g. flickering when moving
    -- between commits in DiffBandit's log. Setting 'tabline' already redraws it
    -- on the next screen update, so only force it where the screen isn't
    -- updated: buffer-pick mode, which blocks on `getchar()`, and command-line
    -- mode. Remove once this is fixed upstream in barbar.nvim.
    local render = require('barbar.ui.render')
    local barbar_state = require('barbar.state')
    local last_tabline
    render.set_tabline = function(tabline)
      tabline = tabline or ''
      if tabline ~= last_tabline then
        last_tabline = tabline
        vim.o.tabline = tabline
        if barbar_state.is_picking_buffer or vim.api.nvim_get_mode().mode:sub(1, 1) == 'c' then
          vim.cmd.redrawtabline()
        end
      end
    end

    vim.api.nvim_create_user_command('BufferCloseAllButVisibleOrPinned', function()
      local bdelete = require('barbar.bbye').bdelete
      local buffer = require('barbar.buffer')
      local render = require('barbar.ui.render')
      local state = require('barbar.state')

      local visible = buffer.activities.Visible
      for _, buffer_number in ipairs(state.buffers) do
        if not state.is_pinned(buffer_number) and buffer.get_activity(buffer_number) < visible then
          bdelete(false, buffer_number)
        end
      end

      render.update()
    end, { desc = 'Close every buffer except those in visible windows or pinned' })

    -- Close the window, and also the buffer unless it's displayed in another window
    local function close_buffer_and_window()
      if #vim.fn.win_findbuf(vim.api.nvim_get_current_buf()) <= 1 then
        vim.cmd.BufferClose()
      end
      -- Fails with E444 if this is the last window
      pcall(vim.cmd.wincmd, 'c')
    end

    map('n', '<M-w>',         '<cmd>BufferClose<CR>')
    map('n', '<M-W>',         close_buffer_and_window)
    map('n', '<leader>bC',    close_buffer_and_window)
    map('n', '<leader><M-w>', '<cmd>BufferClose!<CR>')
    -- Buffer-picking mode
    map('n', '<C-Space>',  '<cmd>BufferPick<CR>')
    map('n', '<leader>bd', '<cmd>BufferPickDelete<CR>')
    -- Sort automatically by...
    map('n', '<leader>bD', '<cmd>BufferOrderByDirectory<CR>')
    map('n', '<leader>bl', '<cmd>BufferOrderByLanguage<CR>')
    map('n', '<leader>bc', '<cmd>BufferClose<CR>')
    map('n', '<leader>br', '<cmd>BufferRestore<CR>')
    map('n', '<leader>bo', '<cmd>BufferCloseAllButVisibleOrPinned<CR>')
    map('n', '<leader>bp', '<cmd>BufferPin<CR>')
    -- Move to previous/next
    map('n', '<C-Tab>',         '<cmd>BufferNext<CR>')
    map('n', '<C-S-Tab>',       '<cmd>BufferPrevious<CR>')
    map('n', '<M-l>',           '<cmd>BufferNext<CR>')
    map('n', '<M-h>',           '<cmd>BufferPrevious<CR>')
    map('n', '<leader><Tab>',   '<cmd>BufferNext<CR>')
    map('n', '<leader><S-Tab>', '<cmd>BufferPrevious<CR>')
    -- Re-order to previous/next
    map('n', '<M-.>', '<cmd>BufferMoveNext<CR>')
    map('n', '<M-,>', '<cmd>BufferMovePrevious<CR>')
    -- Goto buffer in position...
    map('n', '<M-1>',     '<cmd>BufferGoto 1<CR>')
    map('n', '<M-2>',     '<cmd>BufferGoto 2<CR>')
    map('n', '<M-3>',     '<cmd>BufferGoto 3<CR>')
    map('n', '<M-4>',     '<cmd>BufferGoto 4<CR>')
    map('n', '<M-5>',     '<cmd>BufferGoto 5<CR>')
    map('n', '<M-6>',     '<cmd>BufferGoto 6<CR>')
    map('n', '<M-7>',     '<cmd>BufferGoto 7<CR>')
    map('n', '<M-8>',     '<cmd>BufferGoto 8<CR>')
    map('n', '<M-9>',     '<cmd>BufferLast<CR>')
    map('n', '<M-!>',     '<cmd>BufferGoto 1<CR>')
    map('n', '<M-@>',     '<cmd>BufferGoto 2<CR>')
    map('n', '<M-#>',     '<cmd>BufferGoto 3<CR>')
    map('n', '<M-$>',     '<cmd>BufferGoto 4<CR>')
    map('n', '<M-%>',     '<cmd>BufferGoto 5<CR>')
    map('n', '<M-^>',     '<cmd>BufferGoto 6<CR>')
    map('n', '<M-&>',     '<cmd>BufferGoto 7<CR>')
    map('n', '<M-*>',     '<cmd>BufferGoto 8<CR>')
    map('n', '<M-(>',     '<cmd>BufferLast<CR>')
    map('n', '<leader>1', '<cmd>BufferGoto 1<CR>')
    map('n', '<leader>2', '<cmd>BufferGoto 2<CR>')
    map('n', '<leader>3', '<cmd>BufferGoto 3<CR>')
    map('n', '<leader>4', '<cmd>BufferGoto 4<CR>')
    map('n', '<leader>5', '<cmd>BufferGoto 5<CR>')
    map('n', '<leader>6', '<cmd>BufferGoto 6<CR>')
    map('n', '<leader>7', '<cmd>BufferGoto 7<CR>')
    map('n', '<leader>8', '<cmd>BufferGoto 8<CR>')
    map('n', '<leader>9', '<cmd>BufferLast<CR>')
  end
}
