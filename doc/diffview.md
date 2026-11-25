# Diffview

[Documentation index](README.md) · Installed as Neogit's diff integration in
[`lua/plugins/neogit.lua`](../lua/plugins/neogit.lua).

Diffview provides side-by-side diffs, file history, and a merge-conflict tool.
It opens in its own tab. Use `:DiffviewClose`, or `:tabclose` while that tab is
active, to close it.

Inside a view, `<Tab>` / `<S-Tab>` select the next/previous entry and `g?` shows
all mappings for the current panel.

## Choose the right revision expression

```vim
" Working tree against the index; staged changes have their own section
:DiffviewOpen

" All local changes relative to HEAD
:DiffviewOpen HEAD

" Working tree against an older commit
:DiffviewOpen HEAD~2

" Only staged changes, compared with HEAD
:DiffviewOpen --cached

" Changes between two endpoints
:DiffviewOpen HEAD~4..HEAD~2

" Changes introduced by one commit, similar to git show
:DiffviewOpen d4a7b0d^!

" Changes on HEAD relative to its merge base with origin/main
:DiffviewOpen origin/main...HEAD
```

The distinction between `commit` and `commit^!` matters: the former compares
your current files with that commit, while the latter shows just the changes
introduced by that commit. For merge commits, `^!` and parent selection have
additional Git semantics; inspect the result before assuming it is a simple
two-parent diff.

## Restrict a comparison to paths

Put `--` before paths:

```vim
:DiffviewOpen HEAD~2 -- lua/diffview plugin
:DiffviewOpen -- lua/plugins/neogit.lua
:DiffviewOpen -uno
```

`-uno` hides untracked files. Use `-C{path}` (without a space between `-C` and
the path) to target another repository explicitly:

```vim
:DiffviewOpen -C~/src/other-project HEAD~1
```

Normally Diffview infers the repository from the current buffer, then from the
current working directory. Explicit `-C` is useful because this configuration
enables `autochdir`.

## File and line history

```vim
" Every commit affecting the current file
:DiffviewFileHistory %

" Repository history, or history for a path
:DiffviewFileHistory
:DiffviewFileHistory path/to/directory

" History in a revision range
:DiffviewFileHistory --range=origin..HEAD

" Compare history against local files instead of a fixed commit
:DiffviewFileHistory --base=LOCAL

" List and inspect stashes
:DiffviewFileHistory -g --range=stash
```

In the file-history panel, `g!` opens options passed to `git log`. This is
useful for following renames or changing how history is traversed without
leaving the view.

### Trace only selected lines

Visually select lines in a file, then run:

```vim
:'<,'>DiffviewFileHistory
```

This uses Git's line-log mode and is different from ordinary file history: it
focuses on the evolution of those lines. After later edits move or split the
code, the selected range may no longer represent the same logical block.

## Edit the index from a diff

With plain `:DiffviewOpen`, buffers representing the Git index are editable.
Writing one updates the index directly, which allows hunk-level staging by
editing the index side and saving it.

This is not an ordinary scratch diff: **`:w` can change what is staged**.
Prefer [Neogit's partial staging](neogit.md#stage-only-part-of-a-file) when you
want a more explicit stage/unstage interface.

Historical Git buffers are read-only and generally do not provide normal LSP
features. When comparing a range involving `HEAD`, `--imply-local` makes that
end use local files where possible, preserving features such as LSP.

## Merge conflicts

Opening `:DiffviewOpen` during a merge or rebase lists conflicted files and
opens them in a three-way diff. The default horizontal layout shows **OURS**
on the left and **THEIRS** on the right, with the result in the middle.

- `]x` / `[x`: next/previous conflict marker.
- `<leader>co`: choose OURS.
- `<leader>ct`: choose THEIRS.
- `<leader>cb`: choose BASE.
- `<leader>ca`: keep all versions and remove the markers.
- `dx`: remove the conflict region without choosing a version.
- `2do`: obtain a hunk from OURS; `3do`: obtain it from THEIRS.
- `g<C-x>`: cycle available merge-tool layouts.

The file panel displays remaining conflict counts after a file has been
opened. Resolving markers does not finish the Git operation: save the result,
stage it, then continue the merge/rebase from Neogit or the Git CLI.

OURS/THEIRS depend on the Git operation. During a rebase, their intuitive
branch meanings can feel reversed; read the buffer labels rather than relying
on habit.

## If a view looks wrong

1. Check whether you meant `REV`, `REV^!`, `A..B`, or `A...B`.
2. Check whether untracked files were hidden with `-uno`.
3. Check that `--` precedes any path filters.
4. Use `-C{path}` if the repository was inferred incorrectly.
5. Consult `:help diffview` for all command options and panel mappings.
