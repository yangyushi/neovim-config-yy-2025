local commands = require("commands")
local opts = { noremap = true, silent = true }

-- Window splitting with SPACE-v SPACE-s
vim.keymap.set('n', '<leader>v', '<C-w>v', opts)
vim.keymap.set('n', '<leader>s', '<C-w>s', opts)

-- Page Navigation
vim.keymap.set('n', '<leader>h', '<C-w>h', opts)
vim.keymap.set('n', '<leader>j', '<C-w>j', opts)
vim.keymap.set('n', '<leader>k', '<C-w>k', opts)
vim.keymap.set('n', '<leader>l', '<C-w>l', opts)

-- Symbol navigation
vim.keymap.set('n', '<leader>]', vim.lsp.buf.definition, opts)
vim.keymap.set('n', '<leader>[', '<C-o>', opts)
vim.keymap.set('n', '<leader>d', vim.lsp.buf.declaration, opts)
vim.keymap.set('n', '<leader>i', vim.lsp.buf.implementation, opts)
vim.keymap.set('n', '<leader>p', vim.lsp.buf.type_definition, opts)

-- Turn off highlight with SPACE-n
vim.keymap.set('n', '<leader>n', ':nohl<CR>', opts)

-- Completion popup keymaps (Tab/S-Tab/CR/Esc) are handled by blink.cmp
-- (see lua/plugins/blink.lua)

-- C-j / C-k jump between snippet placeholder stops
vim.keymap.set({ 'i', 's' }, '<C-j>', function()
    if vim.snippet.active({ direction = 1 }) then
        return '<cmd>lua vim.snippet.jump(1)<cr>'
    end
    return '<C-j>'
end, { noremap = true, expr = true, replace_keycodes = true })

vim.keymap.set({ 'i', 's' }, '<C-k>', function()
    if vim.snippet.active({ direction = -1 }) then
        return '<cmd>lua vim.snippet.jump(-1)<cr>'
    end
    return '<C-k>'
end, { noremap = true, expr = true, replace_keycodes = true })

-- Substitute with SPACE-r
vim.keymap.set('n', '<leader>r', [[:%s/\<<C-r><C-w>\>/]], opts)

-- Buffer switching mappings
for i = 1, 9 do
    vim.keymap.set('n', '<leader>'..i, ':b'..i..'<CR>', opts)
end

-- Save with SPACE-w
vim.keymap.set('n', '<leader>w', ':bd<CR>', opts)

-- Re-analyse syntax
vim.keymap.set('n', '<leader>m', ':syntax sync fromstart<CR>', opts)

-- Run Files
vim.keymap.set('n', '<D-r>', commands.compile_and_run, opts)
vim.keymap.set('n', '<C-r>', commands.compile_and_run, opts)
vim.keymap.set('n', '<F5>',  commands.compile_and_run, opts)

-- Terminal mode: double-Esc leaves terminal-insert (single Esc still
-- reaches the program), C-w hjkl hops to another window directly
vim.keymap.set('t', '<Esc><Esc>', [[<C-\><C-n>]], opts)
for _, key in ipairs({ 'h', 'j', 'k', 'l' }) do
    vim.keymap.set(
        't',
        '<C-w>' .. key,
        [[<C-\><C-n><C-w>]] .. key,
        opts
    )
end

-- ensure move to next search makes cursor in the center and open folds
vim.keymap.set('n', 'n', 'nzzzv', opts)
vim.keymap.set('n', 'N', 'Nzzzv', opts)

-- use SPACE + y to copy into clipboard
vim.keymap.set('n', '<leader>y', '\"+y', opts)
vim.keymap.set('v', '<leader>y', '\"+y', opts)
vim.keymap.set('n', '<leader>Y', '\"+Y', opts)

-- use SPACE + e/E to go to next/previous errors
vim.keymap.set(
    'n',
    '<leader>e',
    function() -- update for vim.diagnostic.goto_next
        vim.diagnostic.jump{ count = 1, float = true}
    end,
    opts
)
vim.keymap.set(
    'n',
    '<leader>E',
    function() -- update for vim.diagnostic.goto_prev
        vim.diagnostic.jump{ count = -1, float = true}
    end,
    opts
)

-- use SPACE + D to print out diagnostic messages in a floating window
-- (<leader>d is LSP declaration, set above)
vim.keymap.set(
    'n',
    '<leader>D',
    vim.diagnostic.open_float,
    opts
)

-- use SPACE + a to toggle aerial
vim.keymap.set(
    "n",
    "<leader>a",
    "<cmd>AerialToggle!<CR>",
    opts
)
