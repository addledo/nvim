-- Keymap ASCII tables for ZMK boards.
-- A keymap selects its board with a marker on line 1, e.g. `// qmk: glove`.
-- Without a marker, run `:QMK <board>` to set up and format the current buffer.
-- Once set up, qmk.nvim formats keymaps on save using the last selected board.

local layouts = {
  ferris = {
    'x x x x x _ x x x x x',
    'x x x x x _ x x x x x',
    'x x x x x _ x x x x x',
    '_ _ _ x x _ x x _ _ _',
  },
  glove = {
    'x x x x x _ _ _ _ _ _ _ _ _ _ _ x x x x x',
    'x x x x x x _ _ _ _ _ _ _ _ _ x x x x x x',
    'x x x x x x _ _ _ _ _ _ _ _ _ x x x x x x',
    'x x x x x x _ _ _ _ _ _ _ _ _ x x x x x x',
    'x x x x x x _ x x x _ x x x _ x x x x x x',
    'x x x x x _ _ x x x _ x x x _ _ x x x x x',
  },
}

local function setup(board)
  require('qmk').setup({ name = 'LAYOUT', variant = 'zmk', layout = layouts[board] })
end

-- board named by the `// qmk: <board>` marker on line 1, if any
local function marker(buf)
  local first = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or ''
  local board = first:match('^%s*//%s*qmk:%s*(%w+)')
  return layouts[board] and board or nil
end

local function from_marker(buf)
  local board = marker(buf)
  if board then setup(board) end
end

return {
  'codethread/qmk.nvim',
  event = { 'BufReadPre *.keymap', 'BufNewFile *.keymap' },
  cmd = 'QMK',
  config = function()
    vim.api.nvim_create_autocmd('BufEnter', {
      group = vim.api.nvim_create_augroup('MyQMK', {}),
      pattern = '*.keymap',
      desc = 'Set up qmk.nvim from the keymap board marker',
      callback = function(ev) from_marker(ev.buf) end,
    })

    vim.api.nvim_create_user_command('QMK', function(o)
      if not layouts[o.args] then
        return vim.notify('qmk: unknown board ' .. o.args, vim.log.levels.ERROR)
      end
      setup(o.args)
      require('qmk').format()
    end, {
      nargs = 1,
      desc = 'Set up qmk.nvim for a board and format the current buffer',
      complete = function() return vim.tbl_keys(layouts) end,
    })

    -- the plugin may load after BufEnter already fired for the current buffer
    from_marker(0)
  end,
}

-- vim: set commentstring=--\ %s:
