# nvim-dap

[Documentation index](README.md) · Plugin spec:
[`lua/plugins/dap.lua`](../lua/plugins/dap.lua).

Debugging via the Debug Adapter Protocol. The plugin lazy-loads on the first
debug key press, so it costs nothing at startup. External adapters are plain
tools on disk (not Neovim plugins); missing adapters are skipped silently, so
the configuration works before anything is installed.

## Installing adapters

```sh
./scripts/install-debug-adapters.sh [--force]
```

Idempotent; safe to re-run after pulling the config onto a new machine. It
installs:

| Language | Adapter | Location |
|---|---|---|
| JavaScript / TypeScript | [vscode-js-debug](https://github.com/microsoft/vscode-js-debug), run by plain `node` (v22.6+ strips TS types natively) | `~/.local/share/js-debug` |
| C / C++ / Rust | [codelldb](https://github.com/vadimcn/codelldb) | `~/.local/share/codelldb` |
| Python | [debugpy](https://github.com/microsoft/debugpy) via `pip3 install --user` | user site-packages |
| C# | [netcoredbg](https://github.com/Samsung/netcoredbg) | `~/.local/share/netcoredbg` |

The Python adapter is only registered when `import debugpy` succeeds, so a
skipped pip install cannot produce a broken debug session.

## Keys

`<F5>` compiles and runs the current file, so debug keys start at `<F6>`:

| Key | Action |
|---|---|
| `<F6>` | Continue / start a session |
| `<F9>` | Toggle breakpoint |
| `<F10>` | Step over |
| `<F11>` | Step into |
| `<S-F11>` | Step out |
| `<leader>K` | Evaluate expression under cursor (visual: selection) |
| `<leader>x` | Terminate session |

Every stepping/breakpoint key also has a `<leader>` alternative; both sets
work, so you can mix freely:

| Key | Action |
|---|---|
| `<leader>b` | Toggle breakpoint |
| `<leader>B` | Conditional breakpoint (prompts for a condition) |
| `<leader>O` | Step over |
| `<leader>I` | Step into |
| `<leader>U` | Step out (up the call stack) |

A session starts on the first configuration for the buffer's filetype; there
is one launch configuration per language, so `<F6>` is usually all you need.
Breakpoints appear as `●` in the sign column.

## Language notes

- **C / C++**: `compile_and_run` already builds with `-g` beside the source
  file, so the executable prompt defaults to that path.
- **Rust**: the prompt defaults to `target/debug/`; build with
  `cargo build` first.
- **C#**: run `dotnet build` first, then pick the `.dll` (the prompt defaults
  to `bin/Debug/`).
- **JavaScript / TypeScript**: launches the current file with `node`.

There is no DAP UI plugin; expression evaluation uses the built-in
`dap.ui.widgets` hover window, which closes with `q`.
