# Neo-tree

[Documentation index](README.md) · Configuration:
[`lua/plugins/neotree.lua`](../lua/plugins/neotree.lua).

Press `<leader>t` or run `:Neotree toggle`. Neo-tree has three sources in this
configuration: **filesystem**, **buffers**, and **Git status**. Use `<` and `>`
inside the tree to cycle sources; the same key can mean something different in
another source, so check `?` when unsure.

## Filesystem source

| Key | Action |
|---|---|
| `<CR>` | Open a file/directory |
| `o` | Expand/collapse a directory (custom mapping) |
| `h` | Collapse the current directory (custom mapping) |
| `S` / `s` | Open in horizontal/vertical split |
| `t` | Open in a new tab |
| `P` | Toggle floating preview |
| `a` / `A` | Add file/add directory |
| `r` / `b` | Rename full path/rename basename |
| `d` / `T` | Delete/move to trash |
| `c` / `m` | Copy/move to a prompted destination |
| `y`, `x`, `p` | Copy, cut, paste through Neo-tree's clipboard |
| `<C-r>` | Clear Neo-tree's clipboard |
| `R` | Refresh |
| `q` | Close the tree |

Neo-tree's `y`/`x` clipboard is for tree operations; it is not the system
clipboard. File deletion and trash are different operations. `T` is the safer choice when
available, and `u`/`U` can undo/restore supported trash actions.

The configuration shows filtered and hidden items initially, follows the
current file, and watches for external changes. `bind_to_cwd = false` means
Neo-tree does not automatically rebind its root whenever Neovim's directory
changes (notable because `autochdir` is enabled).

`close_if_last_window = false`: closing a file with `:q` leaves Neo-tree open
as the last window, so quitting a file returns you to the tree. Neo-tree never
closes itself while it is the only window in the tab: `q`, `<leader>t` and
`:Neotree close` / `:Neotree toggle` are no-ops in that state (guards in the
plugin spec). Vim refuses to close its last window, so the alternatives would
be quitting Neovim or leaving an empty `[No Name]` window behind. From there,
`:q` still leaves Neovim.

## Buffers source

Switch sources with `<` / `>` until the buffer list appears. `<CR>` opens the
selected buffer. In this source, `d` performs a **buffer delete**, not a file
delete. This is useful for cleaning up hidden buffers without locating their
windows.

## Git status source

The Git source provides lightweight staging without opening Neogit:

| Key | Action |
|---|---|
| `ga` | Stage/add the selected file |
| `gu` | Unstage the selected file |
| `gt` | Toggle staged state |
| `A` | Stage all |
| `gr` | Revert the selected file (destructive) |
| `gc` | Commit |
| `gp` / `gl` | Push/pull |

Use [Neogit](neogit.md) for hunk-level staging, commit inspection, rebase, or
other operations where scope and popup options need closer review.

## Custom mappings that differ from upstream

This configuration assigns `o` to `toggle_node` and `h` to `close_node`. It
also disables Neo-tree's default `oc`, `od`, `og`, `om`, `on`, `os`, and `ot`
mappings to remove the delay after pressing `o`. Therefore, upstream examples
that use those keys for ordering nodes do not apply here. `<Space>` is also
disabled as a tree-local mapping because it is the global leader key.

For every source-specific mapping, press `?` in the active tree or see
`:help neo-tree`.
