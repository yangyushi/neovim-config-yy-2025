# Neovim Configuration Documentation

The leader key is **Space**. Complex plugins have their own task-oriented
guides, including less common workflows and configuration-specific edge cases.

## Plugin guides

| Guide | Topics |
|---|---|
| [Neogit](neogit.md) | Partial staging, commit inspection, fixups, rebases, cherry-picks, reverse/revert, stashes, worktrees |
| [Diffview](diffview.md) | Revision syntax, path filters, file/line history, stash inspection, index editing, merge conflicts |
| [Neo-tree](neo-tree.md) | Filesystem, buffer and Git sources, custom mappings, file operations |
| [nvim-lspconfig](nvim-lspconfig.md) | Server roots, navigation, diagnostics, completion, language-specific caveats |
| [fzf-lua](fzf-lua.md) | File-name search, live content search, picker actions and filtering |

## Completion

LSP completion appears automatically where supported. `<Tab>` / `<S-Tab>`
cycle through candidates and insert the selection, and both `<CR>` and `<Esc>`
accept a selected item (`<Esc>` still leaves Insert mode when the menu is
closed). See the
[LSP guide](nvim-lspconfig.md#completion) for fuzzy matching and snippets.

## Smaller plugins

### Aerial

`<leader>a` toggles the symbol outline without moving focus from the source.
Focus the outline with `<C-w>l` when it is on the right, then use `j`/`k`,
`<CR>` to jump, `o` to fold a group, `q` to close, and `?` for help.

### Undotree

`<leader>u` toggles the current buffer's undo tree. Use `j`/`k`, then `<CR>` to
restore a state; `?` shows help and `q` closes the panel. Restoring a state does
not save the file. Persistent undo is not enabled, so history is only guaranteed
for the current session.

### git-blame.nvim

Blame virtual text is enabled automatically. Useful commands are
`:GitBlameToggle`, `:GitBlameCopySHA`, `:GitBlameOpenCommitURL`, and
`:GitBlameCopyCommitURL`. `:GitBlameCopyPRURL` also requires an authenticated
GitHub CLI (`gh`).

### indent-blankline.nvim

Indent guides are automatic. `:IBLToggle` toggles all guides and
`:IBLToggleScope` toggles the current scope highlight.

## Plugin management and built-in helpers

Use `:Lazy` to inspect plugins, `:Lazy sync` to install/update them, and
`:Lazy clean` to remove undeclared plugins. Exact revisions are recorded in
`lazy-lock.json`.

| Built-in mapping | Action |
|---|---|
| `<leader>v` / `<leader>s` | Vertical/horizontal split |
| `<leader>h/j/k/l` | Focus left/down/up/right window |
| `<leader>1` ... `<leader>9` | Switch to buffer 1 ... 9 |
| `<leader>w` | Close buffer (`:bd`), **not** save |
| `<leader>n` | Clear search highlighting |
| `<leader>r` | Start replacing the word under cursor throughout the file |
| `<leader>y` | Yank to system clipboard (Normal/Visual) |
| `<F5>` | Save if needed, then compile/run the current file |

The runner supports C, C++, Python, JavaScript, TypeScript, Rust, CUDA, Java,
shell, R, and Graphviz when their external tools are installed. Compiled
single-file executables are written beside the source; Rust uses `cargo run`.

`plenary.nvim`, `nui.nvim`, `nvim-web-devicons`, and `nvim-treesitter` are
supporting dependencies and normally need no direct interaction.
