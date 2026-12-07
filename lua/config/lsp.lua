vim.lsp.config.clangd = {
  cmd = { 'clangd', '--background-index' },
  root_markers = { 'compile_commands.json', 'compile_flags.txt', 'Makefile', '.git' },
  filetypes = { 'c', 'cpp' },
}

vim.lsp.config.lua_ls = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
}

vim.lsp.config.rust_analyzer = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", ".git" },
  settings = {
    ["rust-analyzer"] = {
      diagnostics = { enable = false },
    },
  },
}

-- Fast, real-time linting (replaces flake8). Rust-based, checks as you type.
vim.lsp.config.ruff = {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
  init_options = {
    settings = {
      lineLength = 80,
      lint = {
        -- E/W (pycodestyle), F (pyflakes), I (isort), C90 (mccabe complexity)
        select = { "E", "W", "F", "I", "C90" },
        mccabe = { maxComplexity = 25 },
      },
    },
  },
}

-- Incremental type checking (replaces mypy). Reports as you type.
vim.lsp.config.basedpyright = {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "standard", -- off | basic | standard | strict
        autoImportCompletions = true,
        diagnosticsMode = "workspace",
      },
    },
  },
}

vim.lsp.config("roslyn_ls", {
  cmd = {
    "roslyn-language-server",
    "--stdio",
  },
  filetypes = { "cs" },
  root_markers = { "*.sln", "*.slnx", "*.csproj", ".git" },
})


vim.lsp.enable({ "clangd", "lua_ls", "rust_analyzer", "ruff", "basedpyright", "roslyn_ls", "tsc"})

-- Completion is handled by blink.cmp (see lua/plugins/blink.lua); the built-in
-- vim.lsp.completion autotrigger is disabled to avoid two competing menus.
