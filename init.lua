-- General customization shit
vim.o.number = true
vim.o.relativenumber = true
vim.o.swapfile = false
vim.o.smoothscroll = true
vim.o.showmode = false
vim.o.tabstop = 2
vim.o.textwidth = 80
vim.o.colorcolumn = "80"

-- Add plugins from Git
vim.pack.add({
		'https://github.com/rebelot/kanagawa.nvim',
		'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/nvim-mini/mini.nvim',
		'https://github.com/chomosuke/typst-preview.nvim',
		'https://github.com/MeanderingProgrammer/render-markdown.nvim',
		'https://github.com/obsidian-nvim/obsidian.nvim'
})

-- Set color scheme to Kanagawa
vim.cmd.colorscheme('kanagawa-wave')

-- LSP servers (nvim-lspconfig ships the configs; binaries installed separately)
vim.lsp.enable({
  'gopls', 'clangd', 'pyright', 'julials', 'fortls', 'tinymist',
  'rust_analyzer', 'ts_ls',
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'typst',
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = 'en_us'
  end,
})

-- Enable plugins
require('mini.icons').setup()
require('mini.starter').setup()
require('mini.statusline').setup({
  content = {
    -- Section layout of mini's default bar: mode-coloured ends,
    -- Devinfo-coloured inner blocks, Filename-coloured fill
    active = function()
      local _, mode_hl = MiniStatusline.section_mode({})
      local icon = MiniIcons.get('filetype', vim.bo.filetype)
      local git = vim.b.minigit_summary
      local branch = (git and git.head_name) and (' ' .. git.head_name) or ''
      -- %p puts line 1 at 1%; this makes the first line 0%
      local line, last = vim.fn.line('.'), vim.fn.line('$')
      local percent = last > 1 and math.floor((line - 1) * 100 / (last - 1)) or 0
      return MiniStatusline.combine_groups({
        { hl = mode_hl, strings = { icon, '%t', vim.bo.modified and '●' or '' } },
        { hl = 'MiniStatuslineDevinfo', strings = { branch } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = {} },
        '%=',
        { hl = 'MiniStatuslineDevinfo', strings = { percent .. '%%' } },
        { hl = mode_hl, strings = { '%l:' .. vim.fn.charcol('.') } },
      })
    end,
  },
})
require('mini.files').setup()
require('mini.pick').setup()
require('mini.git').setup()
require('mini.diff').setup()
require('mini.completion').setup()
require('mini.pairs').setup()
require('typst-preview').setup()
local zettel_id_pattern = '^' .. string.rep('%d', 12) .. '%-[a-z0-9][a-z0-9%-]*$'

require('obsidian').setup({
  legacy_commands = false,
  workspaces = { { name = 'zettelkasten', path = '~/Documents/Documents - MattBook/zettelkasten' } },
  picker = { name = 'mini.pick' },
  notes_subdir = '01 - Inbox',
  new_notes_location = 'notes_subdir',
  note = { template = 'thought.md' },
  note_id_func = function(title)
    assert(title, 'Enter a title for the new zettel')
    if title:match(zettel_id_pattern) and not title:find('--', 1, true) and not vim.endswith(title, '-') then
      return title
    end
    local slug = vim.fn.tolower(title):gsub('[^a-z0-9]+', '-'):gsub('^-', ''):gsub('-$', '')
    assert(slug ~= '', 'The zettel title needs at least one letter or digit')
    return os.date('%Y%m%d%H%M') .. '-' .. slug
  end,
  note_path_func = function(spec)
    local path = spec.dir / (spec.id .. '.md')
    assert(not vim.uv.fs_lstat(tostring(path)), 'Note already exists: ' .. tostring(path))
    return path
  end,
  frontmatter = { enabled = false }, -- Keep the vault's YAML exactly as written.
  templates = {
    folder = '99 - Metadata/templates',
    date_format = 'YYYY-MM-DD',
    customizations = {
      thought = { notes_subdir = '01 - Inbox' },
      input = { notes_subdir = '02 - Input' },
      output = { notes_subdir = '03 - Output' },
      poem = { notes_subdir = '04 - Poetry' },
    },
    substitutions = {
      date = function(ctx, format)
        -- A supplied timestamp can be older than today; keep `created` in sync with it.
        local id = ctx.type == 'clone_template' and tostring(ctx.partial_note.id)
        if not format and id and id:match(zettel_id_pattern) then
          return id:sub(1, 4) .. '-' .. id:sub(5, 6) .. '-' .. id:sub(7, 8)
        end
        return require('obsidian.date').format(os.time(), format or Obsidian.opts.templates.date_format)
      end,
    },
  },
  link = {
    format = 'shortest',
    auto_update = false,
    style = function(opts)
      local path = tostring(opts.path or '')
      if path ~= '' then
        path = vim.fs.basename(path):gsub('%.md$', '')
      elseif not opts.anchor and not opts.block then
        path = opts.label or '' -- Display label for the completion menu, not inserted text.
      end
      local anchor = opts.anchor
      if type(anchor) == 'table' then anchor = '#' .. anchor.header end
      return require('obsidian.builtin').wiki_link({ path = path, anchor = anchor, block = opts.block })
    end,
  },
  completion = { create_new = false },
  attachments = { folder = '/99 - Metadata/attachments' },
  daily_notes = { enabled = false },
  ui = { enable = false }, -- render-markdown.nvim handles display.
})
require('render-markdown').setup()

-- Keymappings
vim.keymap.set('n', '<leader>ff', '<cmd>Pick files<cr>',     { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', '<cmd>Pick grep_live<cr>', { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fb', '<cmd>Pick buffers<cr>',   { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fh', '<cmd>Pick help<cr>',      { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fr', '<cmd>Pick resume<cr>',    { desc = 'Resume last picker' })
vim.keymap.set('n', '<leader>e', function() MiniFiles.open(vim.api.nvim_buf_get_name(0)) end, { desc = 'Explorer (current file)' })
vim.keymap.set('n', '<leader>E', function() MiniFiles.open(vim.uv.cwd()) end, { desc = 'Explorer (cwd)' })
