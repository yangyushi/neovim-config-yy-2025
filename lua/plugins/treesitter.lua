local parsers = {
  -- languages matching your LSP setup
  "c",
  "cpp",
  "lua",
  "rust",
  "python",
  "c_sharp",
  "javascript",
  "typescript",
  "tsx",
  -- useful extras
  "vim",
  "vimdoc",
  "query",
  "json",
  "markdown",
  "markdown_inline",
  "toml",
  "yaml",
}

-- filetypes to enable treesitter highlighting for
local ft = {
  "c", "cpp", "lua", "rust", "python", "cs",
  "javascript", "javascriptreact", "typescript", "typescriptreact",
  "json", "markdown", "toml", "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,  -- main branch does not support lazy-loading
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup()

    -- no-op for parsers that are already installed
    require("nvim-treesitter").install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      pattern = ft,
      callback = function(ev)
        -- start highlighting if a parser is available
        pcall(vim.treesitter.start, ev.buf)
      end,
    })
  end,
}
