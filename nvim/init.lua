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
vim.lsp.enable({ 'gopls', 'clangd', 'pyright', 'julials', 'fortls', 'tinymist' })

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
require('obsidian').setup({legacy_commands = false, workspaces = {{name = "zettelkasten", path="~/Documents/zettelkasten"},}, picker = {name = "mini.pick"},})
require('render-markdown').setup()

-- Keymappings
vim.keymap.set('n', '<leader>ff', '<cmd>Pick files<cr>',     { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', '<cmd>Pick grep_live<cr>', { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fb', '<cmd>Pick buffers<cr>',   { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fh', '<cmd>Pick help<cr>',      { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fr', '<cmd>Pick resume<cr>',    { desc = 'Resume last picker' })
vim.keymap.set('n', '<leader>e', function() MiniFiles.open(vim.api.nvim_buf_get_name(0)) end, { desc = 'Explorer (current file)' })
vim.keymap.set('n', '<leader>E', function() MiniFiles.open(vim.uv.cwd()) end, { desc = 'Explorer (cwd)' })
