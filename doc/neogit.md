# Neogit

[Documentation index](README.md) · Configuration:
[`lua/plugins/neogit.lua`](../lua/plugins/neogit.lua).

Neogit is a Git porcelain inspired by Magit. Its important interaction pattern
is: **put the cursor on an item or select several items, open a popup, adjust
switches, then choose an action**.

- Open with `<leader>g` or `:Neogit`.
- `?` opens help for the current context.
- `<Tab>` folds/unfolds the item under the cursor.
- `q` closes the current Neogit view; `<C-r>` refreshes the status buffer.
- Diffview is installed, so the `d` popup offers side-by-side diffs. See
  [Diffview](diffview.md) for revision syntax and merge conflicts.

## Status-buffer essentials

| Key | Action |
|---|---|
| `s` / `u` | Stage/unstage the item under the cursor |
| `S` / `U` | Stage all unstaged/unstage all staged changes |
| `<C-s>` | Stage everything, including untracked files |
| `x` | Discard the change under the cursor, after confirmation |
| `<CR>` | Open the file under the cursor |
| `{` / `}` | Previous/next hunk header |
| `c` | Commit popup |
| `P` / `p` | Push/pull popup |
| `b` / `f` | Branch/fetch popup |
| `r` / `m` | Rebase/merge popup |
| `A` / `v` | Cherry-pick/revert popup |
| `Z` / `X` | Stash/reset popup |
| `$` | Git command history |

Uppercase `P` is push; lowercase `p` is pull.

## Stage only part of a file

1. Move to an unstaged file and press `<Tab>` to expose its hunks.
2. Press `s` on a hunk to stage that hunk, or on the filename to stage the
   whole file.
3. For a finer selection, enter linewise Visual mode with `V`, select lines
   within a hunk, and press `s`.

The same cursor/selection granularity applies to `u` and `x`. Be especially
careful with `x`: on a section header its scope is the entire section.

## Create, amend, and fix up commits

For a normal commit, press `c`, then choose **Commit**. Write the message and
press `<C-c><C-c>`; `<C-c><C-k>` aborts the editor.

Useful alternatives in the `c` popup:

- **Extend** adds staged changes to `HEAD` without editing its message.
- **Amend** edits `HEAD` and includes staged changes.
- **Reword** changes only the `HEAD` message and ignores staged changes.
- **Fixup** creates a `fixup!` commit targeting the commit under the cursor or
  a commit selected in the picker.
- **Instant Fixup** creates the fixup and immediately autosquashes it.

To fold ordinary fixup commits into their targets later, open `r` and choose
**Rebase to autosquash**. Amending or rebasing published commits rewrites
history; coordinate before force-pushing them.

Commit-message recovery is available in the editor with `<M-p>` / `<M-n>`
(previous/next message) and `<M-r>` (reset a recovered message).

## Inspect existing commits

- `l`, then `l`: open the current branch's log; `<CR>` on a commit opens its
  metadata and inline diff.
- In the status buffer, unfold **Recent commits** and press `<CR>` on an entry.
- `:NeogitCommit {sha}`: inspect a known commit directly.
- `:NeogitLog`: show history relevant to the current file.
- On a commit in a log, `d` opens Diffview integration for the selected target
  or range.

Inside a commit buffer:

| Key | Action |
|---|---|
| `<Tab>` | Fold/unfold a section |
| `<CR>` on a hunk | Open that historical file version in a read-only tab |
| `<CR>` on a filepath | Jump to that file's diff section |
| `a` on a hunk | Try to jump to the corresponding worktree location |
| `o` | Open the commit on the configured Git hosting service |
| `Y` | Yank commit details, or the current hunk's diff |
| `{` / `}` | Previous/next hunk or diff header |
| `q` / `<Esc>` | Close |

`a` follows current worktree lines, not historical ones, so it can land in the
wrong place after large changes or fail when the file no longer exists.

## Reverse, revert, discard: they are different

These similar operations have deliberately different scopes:

- `x` in the status buffer **discards uncommitted changes** at point.
- `-` on a staged change reverses it into the worktree while keeping the index
  unchanged. It works on a section, file, hunk, or Visual selection.
- `-` in a commit buffer applies the inverse of that committed change to the
  **worktree only**, without creating a commit or staging anything. Its scope
  can be a hunk, one file, or the entire commit depending on cursor position.
- `v` (**Revert**) creates a new commit that reverses selected existing
  commits. **Revert Changes** applies the inverse without committing.

Use `v` for published history. Use `-` when preparing local edits. Check the
status buffer after either operation.

## Rebase and conflict recovery

1. Open `r` and select the desired base, or choose **Rebase interactively**.
2. In the rebase todo buffer, use `p` (pick), `r` (reword), `e` (edit), `s`
   (squash), `f` (fixup), or `d` (drop) on each commit. `gk` / `gj` reorder
   entries and `<CR>` inspects one.
3. Submit the todo with `<C-c><C-c>`, or abort editing with `<C-c><C-k>`.
4. After resolving a conflict and staging the result, open `r` and choose
   **Continue**. **Skip** omits the current commit; **Abort** returns to the
   pre-rebase state.

Neogit enables `--autostash` by default. Conflicts can therefore also occur
when your original uncommitted changes are restored after a successful rebase.
For side-by-side conflict resolution, see [Diffview](diffview.md#merge-conflicts).

## Cherry-pick one commit or a range

Open a log with `l l`. Put the cursor on a commit, or use `V` to select several
commits. Press `A`, then choose:

- **Pick** to copy the commit(s) onto the current branch as new commits.
- **Apply** to put their changes in the worktree without committing them.

During a conflicted sequence, the same popup offers **Continue**, **Skip**, and
**Abort**. Cherry-picked commits have new hashes even when their changes and
messages are identical.

## Stashes and worktrees

Open `Z` for stashes:

- **Stash both** saves index and worktree changes.
- **Apply** restores a stash but keeps it in the stash list.
- **Pop** removes the stash only if application succeeds without conflicts.
- **Drop** deletes the selected stash.

Review the popup switches when untracked files matter. To inspect stash diffs
with revision commands, use `:DiffviewFileHistory -g --range=stash`.

Open `w` for worktrees. A separate worktree is useful for reviewing a branch or
fixing production without stashing the current branch's unfinished work. Each
worktree still shares the repository's commits and refs.

## Configuration-specific edge cases

- Popup switches are remembered per project. Before destructive operations,
  inspect the enabled switches; old options such as `--force` may still be set.
  `:NeogitResetState` clears saved popup flags globally.
- fzf-lua is installed for file and content search, but Neogit is not
  configured to use it for selection. Normal log, branch, and commit selection
  continues to use Neogit's default interface.
- The status buffer respects Git's `status.showUntrackedFiles` setting. If
  untracked files appear missing, inspect that Git setting before Neogit.
- The full upstream reference is available with `:help neogit`.
