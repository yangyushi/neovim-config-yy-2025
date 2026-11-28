return {
    'ggml-org/llama.vim',
    lazy = false,
    init = function()
        local ok, local_config = pcall(require, "local.llama")
        vim.g.llama_config = vim.tbl_deep_extend("force", {
            show_info = 0,
            auto_fim = false,
        }, ok and local_config or {})
        require("llama_status").setup()
    end,
    keys = {
        {
            "<F3>",
            "<cmd>LlamaToggle<cr>",
            mode = { "n", "i" },
            desc = "Toggle llama.vim",
        },
    },
}
