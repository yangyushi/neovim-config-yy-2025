# llama.vim

[Documentation index](README.md) · Configuration:
[`lua/plugins/llama.lua`](../lua/plugins/llama.lua).

llama.vim provides local fill-in-the-middle (FIM) completion and optional
instruction-based edits through a **running llama.cpp server**. The plugin does
not download a model or launch the server. It requires `curl` and network access
to the configured endpoint (localhost by default).

## Start a compatible server

The plugin defaults to:

- FIM: `http://127.0.0.1:8012/infill`
- Instruction edits: `http://127.0.0.1:8012/v1/chat/completions`

A minimal server launch using one of llama.cpp's FIM presets is:

```sh
llama-server --fim-qwen-3b-default --port 8012
```

Choose a preset/model suitable for your available memory. The explicit port is
important because llama.cpp and llama.vim do not necessarily share the same
default. Instruction editing additionally needs an instruct/chat-compatible
model endpoint; a FIM-only deployment may support completion but not
`:LlamaInstruct`.

Run `:LlamaStatus` after loading the plugin to check model availability.

## Loading and enabling

The plugin loads at startup and is enabled by default, but automatic FIM
requests are off (`auto_fim = false`), so the statusline starts in `FIM MANUAL`
mode. `<F3>` in Normal or Insert mode toggles the plugin itself. The equivalent
commands are:

```vim
:LlamaEnable
:LlamaDisable
:LlamaToggle
```

## Statusline indicator

The right side of the built-in statusline displays the live FIM state:

| Indicator | Meaning |
|---|---|
| `FIM ON` | Automatic completion is enabled and the model is loaded |
| `FIM READY` | A suggestion is available to accept |
| `FIM LOADING` | The server is loading the configured model |
| `FIM IDLE` | Enabled, but the configured model is not currently loaded |
| `FIM MANUAL` | Automatic requests are off; `<leader>llf` still requests manually |
| `FIM OFF` | llama.vim is disabled; press `<F3>` to enable it |
| `FIM OFFLINE` | The configured llama.cpp server is unreachable |

The model state refreshes every two seconds without blocking editing. Use
`:LlamaStatus` for a more detailed server/model check.

## FIM completion

Automatic suggestions only appear as you move/type in Insert mode when
auto-FIM is enabled; by default it is off, so request completions manually with
`<leader>llf` or enable automatic requests with `:LlamaToggleAutoFim`. Inline
inference metrics are disabled with `show_info = 0`; only the suggestion and
the separate statusline state are displayed.

| Key | Action |
|---|---|
| `<Tab>` | Accept the full suggestion |
| `<S-Tab>` | Accept only its first line |
| `<leader>ll]` | Accept one word |
| `<leader>llf` | Manually request a completion |
| `<C-L>` / `<C-H>` | Cycle cached next/previous completions |

Use `:LlamaToggleAutoFim` to enable automatic requests again for the session.
Automatic requests are disabled by default because a small local model (around
4B parameters) produces suggestions too weak to justify the per-keystroke
cost. Keeping them off also helps on battery, with a remote server, or when
cursor movement causes too many requests.

Keep only one AI inline completion provider enabled at a time; LSP completion
has separate Ctrl-based mappings.

## Instruction-based editing

1. Select code in Visual mode.
2. Press `<leader>lli` (or run `:LlamaInstruct`).
3. Enter an instruction such as "add error handling without changing the API".
4. Review the generated result.
5. Press `<Tab>` to accept or `<Esc>` to cancel.

Afterward, `<leader>llr` reruns the instruction and `<leader>llc` continues it.
Treat the result as an unreviewed edit: inspect the diff and run tests before
accepting it as final.

## Multiple machines or models

Machine-specific endpoints and model names belong in `lua/local/llama.lua`,
which is ignored by Git. For example:

```lua
return {
    endpoint_fim = "http://127.0.0.1:8012/infill",
    endpoint_inst = "http://127.0.0.1:8012/v1/chat/completions",
    model_fim = "my-router-model",
    model_inst = "my-router-model",
}
```

Omit `model_fim` and `model_inst` when the server does not require a model
name. The statusline automatically follows the configured endpoint and model.

Named profiles switch both FIM and instruction endpoints to another server.
Profile customization belongs in an `init` function so it runs before the
plugin loads:

```lua
init = function()
    vim.g.llama_config = {
        profiles = {
            local_gpu = "http://127.0.0.1:8012",
            workstation = "http://192.168.1.20:8080",
        },
        profile = "local_gpu",
    }
end,
```

Then use:

```vim
:LlamaProfile                " Show active/available profiles
:LlamaProfile workstation    " Switch both endpoints
:LlamaProfileReset           " Restore startup configuration
```

A selected profile is persisted across sessions and takes precedence over the
startup profile until `:LlamaProfileReset`. Remote endpoints send surrounding
code and editing context to that machine; do not point them at an untrusted
service for private repositories.

## Performance and troubleshooting

- **No suggestions:** run `:LlamaStatus`, verify the configured server (port
  8012 by default), and make sure the statusline does not show `FIM OFF` or
  `FIM OFFLINE`.
- **FIM works but instructions fail:** the chat model/endpoint is missing or
  incompatible; FIM and instruct capabilities are separate requirements.
- **Slow responses:** use a smaller model/context, disable auto-FIM, or trigger
  manually. The server's batch, context, and cache-reuse options also affect
  latency and memory use.
- **Unexpected endpoint:** inspect `:LlamaProfile`; a persisted profile can
  override the Lua configuration.
- **Need request details:** `<leader>lld` or `:LlamaDebugToggle` opens the debug
  pane; `:LlamaDebugClear` clears it.

See `:help llama` and `:help llama_config` for all server, context, model, and
key-mapping options.
