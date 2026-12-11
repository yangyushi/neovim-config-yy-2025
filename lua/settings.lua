vim.g.mapleader = ' '

-- Disable unused remote plugin providers (no Perl/Ruby/Python plugins in use)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- Allow project specific vimrc file
vim.o.exrc = true
vim.o.secure = true

-- Formatting
vim.o.fileformat = 'unix'

-- Always save files with LF (Linux) line endings, even when the file
-- on disk was CRLF (dos)
vim.api.nvim_create_autocmd('BufWritePre', {
    group = vim.api.nvim_create_augroup('ForceUnixEol', { clear = true }),
    callback = function()
        if not vim.bo.binary then
            vim.bo.fileformat = 'unix'
        end
    end,
})
vim.o.background = 'dark'
vim.o.signcolumn = 'yes'

-- Indentation
vim.o.autoindent = true
vim.o.expandtab = true
vim.o.smarttab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99

-- Fall back to indent folding for buffers without a treesitter parser
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('FoldFallback', { clear = true }),
    callback = function(ev)
        if not pcall(vim.treesitter.get_parser, ev.buf) then
            vim.wo[ev.buf][0].foldmethod = "indent"
        end
    end,
})

-- 2-space indentation for JS/TS and friends
local web_indent_group = vim.api.nvim_create_augroup('WebIndent', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
    group = web_indent_group,
    pattern = {
        'javascript', 'javascriptreact', 'javascript.jsx',
        'typescript', 'typescriptreact', 'typescript.tsx',
        'css', 'scss', 'less', 'html', 'vue', 'svelte'
    },
    callback = function()
        vim.bo.tabstop = 2
        vim.bo.shiftwidth = 2
        vim.bo.softtabstop = 2
        vim.bo.expandtab = true
    end,
})

-- Highlighting
vim.o.hlsearch = true
vim.o.showmatch = true
vim.o.incsearch = false

-- Relative line number
vim.o.number = true
vim.o.relativenumber = true

-- Clipboard
vim.opt.clipboard = 'unnamedplus'
if not vim.g.neovide and (vim.env.SSH_TTY or vim.env.SSH_CONNECTION)
then
    vim.g.clipboard = 'osc52'  -- use OSC52 when running remotely in a terminal.
end

-- On WSL, pin the clipboard provider. The check uses fs_stat() on the fixed
-- install path instead of executable(), which would scan the slow /mnt/c
-- Windows PATH entries at every startup (~100ms penalty).
local win32yank = '/mnt/c/Program Files/Neovim/bin/win32yank.exe'
if vim.fn.has('wsl') == 1 and vim.uv.fs_stat(win32yank) then
    vim.g.clipboard = 'win32yank'
end

-- Other settings
vim.o.autochdir = true
vim.o.ruler = false
vim.o.colorcolumn = ""
vim.o.wrap = false

-- Encoding
vim.o.encoding = 'utf-8'
vim.o.fileencoding = 'utf-8'

-- LSP appearance
vim.diagnostic.config({ virtual_text = true })

-- New style for SHIFT-K pop up
vim.o.winborder = 'rounded'

-- Auto Completion
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }

-- Setting Colourscheme
vim.cmd.colorscheme("habamax")

-- Conserve terminal transparency
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })

-- Make neovide (windoes app) transparent
if vim.g.neovide then
    vim.g.neovide_opacity = 0.7
    vim.g.neovide_cursor_animation_length = 0.05
end
