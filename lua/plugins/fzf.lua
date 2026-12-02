return {
    'ibhagwan/fzf-lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {},
    keys = {
        {
            "<leader>f",
            function() require("fzf-lua").files() end,
            mode = { "n" },
            desc = "Fuzzy find files",
        },
        {
            "<leader>x",
            function() require("fzf-lua").live_grep() end,
            mode = { "n" },
            desc = "Live grep file contents",
        },
    },
}
