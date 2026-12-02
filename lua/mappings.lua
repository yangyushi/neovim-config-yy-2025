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

-- TAB cycles through completion items (inserts selection), S-TAB goes backwards
vim.keymap.set('i', '<Tab>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-n>'
    end
    return '<Tab>'
end, { noremap = true, expr = true, replace_keycodes = true })

vim.keymap.set('i', '<S-Tab>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-p>'
    end
    return '<S-Tab>'
end, { noremap = true, expr = true, replace_keycodes = true })

-- CR confirms the selected completion item, plain newline otherwise
vim.keymap.set('i', '<CR>', function()
    if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 then
        return '<C-y>'
    end
    return '<CR>'
end, { noremap = true, expr = true, replace_keycodes = true })

-- Esc closes the popup first, exits insert mode otherwise
vim.keymap.set('i', '<Esc>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-e>'
    end
    return '<Esc>'
end, { noremap = true, expr = true, replace_keycodes = true })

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

-- use SPACE + d to print out diagnostic messages in a floating window
vim.keymap.set(
    'n',
    '<leader>d',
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
