-- Set <space> as the leader key.
-- Must happen before plugins are loaded.
vim.g.mapleader = ' '
vim.g.have_nerd_font = true

-- ============================================================================
-- Core options
-- ============================================================================

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.list = true

-- Search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Indentation
local indent = 4
vim.o.expandtab = true
vim.o.shiftwidth = indent
vim.o.tabstop = indent
vim.o.softtabstop = indent

-- Display
vim.o.termguicolors = true
vim.o.signcolumn = 'yes'
vim.o.showmode = false
vim.o.winborder = 'rounded'
-- vim.o.wrap = false
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.cmdheight = 0
vim.o.laststatus = 3 -- single global statusline

-- Editing and persistence
vim.o.undofile = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Sync clipboard between OS and Neovim after the UI attaches to avoid startup cost.
-- See `:h 'clipboard'`
vim.api.nvim_create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})

-- ============================================================================
-- Core keymaps
-- ============================================================================

-- Clear search highlights in normal mode.
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlights' })

-- Exit terminal mode.
vim.keymap.set('t', '<C-x>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Open a terminal in a split.
vim.keymap.set('n', '<A-h>', function()
  vim.cmd.split()
  vim.cmd.terminal()
  vim.cmd.startinsert()
end, { desc = 'Open terminal in horizontal split' })
vim.keymap.set('n', '<A-v>', function()
  vim.cmd.vsplit()
  vim.cmd.terminal()
  vim.cmd.startinsert()
end, { desc = 'Open terminal in vertical split' })

-- NvChad-style window navigation.
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Move focus to the right window' })

-- NvChad-style insert mode navigation.
vim.keymap.set('i', '<C-h>', '<Left>', { desc = 'Move left' })
vim.keymap.set('i', '<C-j>', '<Down>', { desc = 'Move down' })
vim.keymap.set('i', '<C-k>', '<Up>', { desc = 'Move up' })
vim.keymap.set('i', '<C-l>', '<Right>', { desc = 'Move right' })

-- Save file and copy whole file.
vim.keymap.set('n', '<C-s>', '<cmd>w<CR>', { desc = 'Save file' })
vim.keymap.set('n', '<C-c>', '<cmd>%y+<CR>', { desc = 'Copy whole file' })

-- Toggle comments.
vim.keymap.set('n', '<leader>/', 'gcc', { remap = true, desc = 'Toggle comment' })
vim.keymap.set('v', '<leader>/', 'gc', { remap = true, desc = 'Toggle comment' })

-- ============================================================================
-- Core autocommands
-- ============================================================================

-- Highlight when yanking text. See `:h vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  callback = function()
    vim.hl.on_yank()
  end,
})

-- ============================================================================
-- Core diagnostics
-- ============================================================================

vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = true,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

vim.keymap.set('n', '<leader>ds', vim.diagnostic.setloclist, { desc = 'Open diagnostic loclist' })

-- ============================================================================
-- Plugins
-- ============================================================================

-- Theme ----------------------------------------------------------------------
vim.pack.add {
  'https://github.com/ellisonleao/gruvbox.nvim',
}
require('gruvbox').setup {
  transparent_mode = true,
}
vim.cmd.colorscheme('gruvbox')

-- Picker ---------------------------------------------------------------------
vim.pack.add {
  'https://github.com/ibhagwan/fzf-lua',
}
local fzf = require('fzf-lua')
fzf.setup { fzf_colors = true }

-- NvChad-style picker mappings.
vim.keymap.set('n', '<leader>ff', fzf.files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fa', function()
  fzf.files { hidden = true, no_ignore = true, follow = true }
end, { desc = 'Find all files' })
vim.keymap.set('n', '<leader>fw', fzf.live_grep, { desc = 'Live grep' })
vim.keymap.set('n', '<leader>fW', fzf.grep_cword, { desc = 'Grep word under cursor' })
vim.keymap.set('v', '<leader>fW', fzf.grep_visual, { desc = 'Grep visual selection' })
vim.keymap.set('n', '<leader>fb', fzf.buffers, { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>fh', fzf.helptags, { desc = 'Find help tags' })
vim.keymap.set('n', '<leader>fo', fzf.oldfiles, { desc = 'Find old files' })
vim.keymap.set('n', '<leader>fz', fzf.blines, { desc = 'Find in current buffer' })
vim.keymap.set('n', '<leader>fd', fzf.diagnostics_document, { desc = 'Document diagnostics' })
vim.keymap.set('n', '<leader>fD', fzf.diagnostics_workspace, { desc = 'Workspace diagnostics' })
vim.keymap.set('n', '<leader>fk', fzf.keymaps, { desc = 'Find keymaps' })
vim.keymap.set('n', '<leader>fc', fzf.commands, { desc = 'Find commands' })
vim.keymap.set('n', '<leader>fr', fzf.resume, { desc = 'Resume last picker' })
vim.keymap.set('n', '<leader>f?', fzf.builtin, { desc = 'Picker list' })

-- Completion -----------------------------------------------------------------
vim.pack.add {
  'https://github.com/nvim-mini/mini.completion',
}

require('mini.completion').setup {}

-- Keymap discovery -----------------------------------------------------------
vim.pack.add {
  'https://github.com/folke/which-key.nvim',
}
require('which-key').setup {
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { '<leader>f', group = '[F]ind / [F]ormat' },
    { '<leader>d', group = '[D]iagnostics' },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
    { '<leader>t', group = '[T]oggle' },
    { 'gr', group = 'LSP Actions', mode = { 'n' } },
  },
}

-- Quickfix -------------------------------------------------------------------
vim.pack.add {
  'https://github.com/stevearc/quicker.nvim',
}
require('quicker').setup {}
vim.keymap.set('n', '<leader>q', function()
  require('quicker').toggle()
end, { desc = 'Toggle quickfix' })
vim.keymap.set('n', '<leader>l', function()
  require('quicker').toggle { loclist = true }
end, { desc = 'Toggle location list' })

-- Git ------------------------------------------------------------------------
vim.pack.add {
  'https://github.com/lewis6991/gitsigns.nvim',
}
local gitsigns = require('gitsigns')
gitsigns.setup {
  on_attach = function(bufnr)
    -- Navigation
    vim.keymap.set('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gitsigns.nav_hunk 'next'
      end
    end, { buffer = bufnr, desc = 'Jump to next git change' })

    vim.keymap.set('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gitsigns.nav_hunk 'prev'
      end
    end, { buffer = bufnr, desc = 'Jump to previous git change' })

    -- Visual mode hunk actions
    vim.keymap.set('v', '<leader>hs', function()
      gitsigns.stage_hunk { vim.fn.line('.'), vim.fn.line('v') }
    end, { buffer = bufnr, desc = 'Stage git hunk' })
    vim.keymap.set('v', '<leader>hr', function()
      gitsigns.reset_hunk { vim.fn.line('.'), vim.fn.line('v') }
    end, { buffer = bufnr, desc = 'Reset git hunk' })

    -- Normal mode hunk actions
    vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { buffer = bufnr, desc = 'Stage git hunk' })
    vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { buffer = bufnr, desc = 'Reset git hunk' })
    vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { buffer = bufnr, desc = 'Stage buffer' })
    vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { buffer = bufnr, desc = 'Reset buffer' })
    vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { buffer = bufnr, desc = 'Preview git hunk' })
    vim.keymap.set('n', '<leader>hi', gitsigns.preview_hunk_inline, { buffer = bufnr, desc = 'Preview git hunk inline' })
    vim.keymap.set('n', '<leader>hb', function()
      gitsigns.blame_line { full = true }
    end, { buffer = bufnr, desc = 'Blame line' })
    vim.keymap.set('n', '<leader>hd', gitsigns.diffthis, { buffer = bufnr, desc = 'Diff against index' })
    vim.keymap.set('n', '<leader>hD', function()
      gitsigns.diffthis '~'
    end, { buffer = bufnr, desc = 'Diff against last commit' })
    vim.keymap.set('n', '<leader>hq', gitsigns.setqflist, { buffer = bufnr, desc = 'Quickfix changes in this file' })
    vim.keymap.set('n', '<leader>hQ', function()
      gitsigns.setqflist 'all'
    end, { buffer = bufnr, desc = 'Quickfix changes in all files' })

    -- Toggles
    vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { buffer = bufnr, desc = 'Toggle line blame' })
    vim.keymap.set('n', '<leader>tw', gitsigns.toggle_word_diff, { buffer = bufnr, desc = 'Toggle word diff' })

    -- Text object
    vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk, { buffer = bufnr, desc = 'Select git hunk' })
  end,
}

-- Print the git blame for the current line.
vim.api.nvim_create_user_command('GitBlameLine', function()
  local line_number = vim.fn.line('.')
  local filename = vim.api.nvim_buf_get_name(0)
  print(vim.system({ 'git', 'blame', '-L', line_number .. ',+1', filename }):wait().stdout)
end, { desc = 'Print the git blame for the current line' })

-- Formatting -----------------------------------------------------------------
vim.pack.add {
  'https://github.com/stevearc/conform.nvim',
}
require('conform').setup {
  formatters_by_ft = {
    rust = { 'rustfmt' },
    lua = { 'stylua' },
    html = { 'prettier' },
    css = { 'prettier' },
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    python = { 'ruff_format' },
  },
  default_format_opts = { lsp_format = 'fallback' },
}
vim.keymap.set({ 'n', 'x' }, '<leader>fm', function()
  require('conform').format { lsp_format = 'fallback' }
end, { desc = 'Format buffer' })

-- Pairs and surroundings -----------------------------------------------------
vim.pack.add {
  'https://github.com/nvim-mini/mini.pairs',
  'https://github.com/nvim-mini/mini.surround',
}
require('mini.pairs').setup {}
require('mini.surround').setup {}

-- Statusline -----------------------------------------------------------------
vim.pack.add({
    'https://github.com/nvim-tree/nvim-web-devicons',
    'https://github.com/nvim-lualine/lualine.nvim'
})
require('nvim-web-devicons').setup { default = true }
require('lualine').setup {
    options = {
        theme = 'gruvbox_dark'
    }
}
-- Tree-sitter ----------------------------------------------------------------
-- See `:help nvim-treesitter`
vim.pack.add {
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
}

local parsers = {
  'bash',
  'c',
  'css',
  'diff',
  'html',
  'javascript',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'rust',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
}
require('nvim-treesitter').install(parsers)

local function treesitter_try_attach(buf, language)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  if not vim.treesitter.language.add(language) then
    return
  end

  vim.treesitter.start(buf, language)

  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
  if has_indent_query then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match
    local language = vim.treesitter.language.get_lang(filetype)
    if not language then
      return
    end

    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'
    if vim.tbl_contains(installed_parsers, language) then
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      require('nvim-treesitter').install(language):await(function()
        treesitter_try_attach(buf, language)
      end)
    else
      treesitter_try_attach(buf, language)
    end
  end,
})

-- LSP ------------------------------------------------------------------------
vim.pack.add {
  'https://github.com/neovim/nvim-lspconfig',
}

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      diagnostics = { globals = { 'vim' } },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
      telemetry = { enable = false },
    },
  },
})

local servers = {
  'rust_analyzer',
  'lua_ls',
  'html',
  'cssls',
  'ts_ls',
  'pyright',
  'ruff',
}
vim.lsp.enable(servers)

local lsp_highlight_group = vim.api.nvim_create_augroup('lsp-highlight', { clear = true })
local lsp_detach_group = vim.api.nvim_create_augroup('lsp-detach', { clear = true })

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    map('grD', vim.lsp.buf.declaration, 'Go to declaration')
    map('grd', fzf.lsp_definitions, 'Find definitions')
    map('grr', fzf.lsp_references, 'Find references')
    map('gri', fzf.lsp_implementations, 'Find implementations')
    map('grt', fzf.lsp_typedefs, 'Find type definitions')
    map('gO', fzf.lsp_document_symbols, 'Document symbols')
    map('gW', fzf.lsp_live_workspace_symbols, 'Workspace symbols')

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    if client:supports_method('textDocument/documentHighlight', buf) then
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = lsp_highlight_group,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        group = lsp_highlight_group,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = lsp_detach_group,
        buffer = buf,
        callback = function()
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = lsp_highlight_group, buffer = buf }
          vim.api.nvim_clear_autocmds { group = lsp_detach_group, buffer = buf }
        end,
      })
    end

    if client:supports_method('textDocument/inlayHint', buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf })
      end, 'Toggle inlay hints')
    end
  end,
})

-- Indent guides --------------------------------------------------------------
vim.pack.add {
  'https://github.com/lukas-reineke/indent-blankline.nvim',
}
require('ibl').setup {
  scope = { enabled = true }, -- highlights the current Treesitter scope
}
