# fzf-lua

[Documentation index](README.md) · Plugin spec:
[`lua/plugins/fzf.lua`](../lua/plugins/fzf.lua).

fzf-lua provides fuzzy file-name search and live full-text search. It uses the
external `fzf` executable and `nvim-web-devicons` for file icons. The `fzf`
binary is required; ripgrep (`rg`) is required for live grep and is also used
to list files when available. File listing prefers `fd`, then `rg`, then
`find`.

## Open a picker

| Mapping | Action |
|---|---|
| `<leader>f` | Fuzzy-find files by name |
| `<leader>x` | Search file contents with live grep |

The leader key is **Space**. Both commands run from the current working
directory; this configuration enables `autochdir`, so that normally follows
the current file's directory.

File listing includes hidden files but respects `.gitignore` by default. Live
grep excludes hidden files and respects `.gitignore` by default.

## Select and open results

| Key | Action |
|---|---|
| `<Tab>` | Select an item and move to the next one |
| `<S-Tab>` | Select an item and move to the previous one |
| `<CR>` | Open one selection; send multiple selections to quickfix |
| `<C-s>` / `<C-v>` | Open in a horizontal/vertical split |
| `<C-t>` | Open in a new tab |
| `<Alt-a>` | Toggle selection of all items |
| `<Alt-q>` | Send selected items to quickfix |
| `<F4>` | Toggle the preview |
| `<Esc>` | Close the picker |

These picker mappings are local to fzf-lua; the insert-mode completion
`<Tab>`, `<CR>`, and `<Esc>` mappings do not apply here.

## Filter live grep

With `<leader>x`, results update as the search text changes. Append ` -- `
and a glob to restrict the search, for example:

```text
parse_config -- *.lua
TODO -- *.c
```

The glob is passed to ripgrep with `--iglob`, so `*.lua` matches Lua files in
subdirectories as well. Live grep uses smart-case matching: lowercase queries
are case-insensitive, while a query containing uppercase letters is
case-sensitive.

Use `<C-g>` inside the picker to switch between live grep and fixed-pattern
grep. With fixed-pattern grep, editing the prompt refines the displayed results
without restarting the content search.

To resume the most recent picker, run:

```vim
:FzfLua resume
```

See `:FzfLua` for other available pickers and `:help fzf-lua` for all options.
