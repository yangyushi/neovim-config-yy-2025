# nvim-lspconfig and language features

[Documentation index](README.md) · Plugin spec:
[`lua/plugins/nvim-lspconfig.lua`](../lua/plugins/nvim-lspconfig.lua) · Server
configuration: [`lua/config/lsp.lua`](../lua/config/lsp.lua).

nvim-lspconfig supplies server definitions; the actual language servers are
external executables. Opening a matching file starts a server only when that
executable is installed and a project root can be identified.

## Servers and root detection

| Filetype | Executable | Root markers |
|---|---|---|
| C / C++ | `clangd` | `compile_commands.json`, `compile_flags.txt`, `Makefile`, `.git` |
| Lua | `lua-language-server` | `.luarc.json`, `.luarc.jsonc`, `.git` |
| Python | `pylsp` | `pyproject.toml`, `setup.py`, `requirements.txt`, `.git` |
| Rust | `rust-analyzer` | `Cargo.toml`, `.git` |
| JavaScript / TypeScript | `tsc` (TypeScript 7+) | package manager lockfile (e.g. `package-lock.json`, `pnpm-lock.yaml`), `.git` |
| C# | `roslyn-language-server` | `.sln`, `.slnx`, `.csproj`, `.git` |

For reliable C/C++ indexing, generate `compile_commands.json` in the project.
For TypeScript, install `typescript@7`; its native binary runs as an LSP
server (`tsc --lsp --stdio`). nvim-lspconfig's `tsc` definition prefers each
project's own `node_modules/.bin/tsc` and falls back to one on `$PATH`;
projects pinned to TypeScript 6 or older are skipped, since their binary does
not support `--lsp`.

## Navigation and refactoring

| Key | Action |
|---|---|
| `<leader>]` | Definition |
| `<leader>[` / `<C-o>` | Return to previous jump location |
| `<leader>i` | Implementation |
| `<leader>p` | Type definition |
| `gri` | Implementation (Neovim default alternative) |
| `grr` | References |
| `grn` | Rename symbol |
| `gra` | Code actions (Normal or Visual mode where supported) |
| `gO` | Document symbols |
| `K` | Hover documentation |

Jumps use Neovim's jumplist. `<C-o>` goes back and `<C-i>` goes forward, which
is often more reliable than trying to remember which buffer a definition came
from.

The earlier custom declaration mapping on `<leader>d` is overwritten later by
the diagnostic mapping in `lua/mappings.lua`; **`<leader>d` shows diagnostics,
not declarations** in the current configuration.

## Diagnostics

Diagnostics appear as virtual text inline.

- `<leader>e`: next diagnostic with a floating detail window.
- `<leader>E`: previous diagnostic with details.
- `<leader>d`: show the current line's diagnostic in a float.
- `:lua vim.diagnostic.setqflist()`: put diagnostics in the quickfix list when
  you want to navigate them as a list.

Rust-analyzer diagnostics are deliberately disabled in `lua/config/lsp.lua`.
For Python, `pycodestyle` and `pyflakes` are disabled while flake8 is enabled
with a line-length limit of 80 and complexity limit of 25; the flake8 plugin
and its checks must be available to `pylsp`.

## Completion

Supported servers enable Neovim's built-in completion with automatic trigger.
The menu contains LSP suggestions; there is no separate AI or buffer-word
source in the automatic menu.

| Key | Action |
|---|---|
| `<Tab>` / `<S-Tab>` | Select the next/previous item and insert it |
| `<CR>` | Accept the selected item; insert a newline when no item is selected |
| `<Esc>` | Dismiss the menu; press again to leave Insert mode |
| `<C-n>` / `<C-p>` | Alternative next/previous selection |
| `<C-e>` | Alternative way to cancel completion |
| `<C-j>` / `<C-k>` | Jump forward/backward through active snippet placeholders |

The `completeopt` setting uses `menu`, `menuone`, `noselect`, `popup`, and
`fuzzy`. Nothing is selected when the menu opens, selecting an item inserts it,
a documentation popup is shown when available, and fuzzy matching allows
abbreviations such as `fb` to match `foo_bar`. Typing alone does not choose a
candidate.

LSP-provided snippets use Neovim's built-in `vim.snippet` support. Use
`<C-j>` / `<C-k>` to move between their placeholders; there is no additional
snippet collection or AI completion plugin.

For words already present in a buffer that the language server does not
suggest, type a prefix and invoke Vim's keyword completion with `<C-n>`.
`<C-x><C-f>` opens file-path completion. These are manual sources rather than
part of the automatic LSP menu.

## Formatting and code actions

There is no dedicated format mapping. When the active server supports it, run:

```vim
:lua vim.lsp.buf.format()
```

Use `gra` for server-provided actions such as imports, quick fixes, or refactors.
Availability depends on the server and cursor context; a code-action menu being
empty does not necessarily mean the server failed.

## When a server does not attach

1. Verify its executable is on `PATH` (for example, `clangd --version`).
2. Check that the current filetype matches the table above.
3. Check for a root marker; opening a standalone file outside the expected
   project layout can select a different root or prevent project-wide results.
4. Run `:checkhealth vim.lsp` for active clients and configuration details.
5. Inspect logs with `:LspLog` when a server starts but crashes or misbehaves.

Multiple clients can attach to one buffer. Diagnostics, completion, and code
actions may then come from different sources, so inspect the active clients
before changing configuration.

See `:help vim.lsp` for Neovim's API and `:help lspconfig` for plugin-specific
server definitions.
