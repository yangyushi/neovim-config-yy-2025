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

`<F3>` in Normal or Insert mode runs `:LlamaToggle`. The plugin is lazy-loaded
by this key and defaults to enabled at load time, so the first press loads and
then toggles it off. **Press `<F3>` again after the first load to enable it.**
Later presses toggle normally.

Explicit commands avoid that first-load ambiguity:

```vim
:LlamaEnable
:LlamaDisable
:LlamaToggle
```

## FIM completion

In Insert mode, automatic suggestions appear as you move/type while auto-FIM is
enabled.

| Key | Action |
|---|---|
| `<Tab>` | Accept the full suggestion |
| `<S-Tab>` | Accept only its first line |
| `<leader>ll]` | Accept one word |
| `<leader>llf` | Manually request a completion |
| `<C-L>` / `<C-H>` | Cycle cached next/previous completions |

Use `:LlamaToggleAutoFim` to disable automatic requests while retaining manual
completion with `<leader>llf`. This is useful on battery, with a remote server,
or when cursor movement causes too many requests.

Copilot also accepts inline suggestions with Tab. Keep only one AI completion
provider enabled at a time; LSP completion has separate Ctrl-based mappings.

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

Named profiles switch both FIM and instruction endpoints to another server.
Following this repository's plugin-spec style, profile customization belongs in
an `init` function so it runs before this lazy-loaded plugin:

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

- **No suggestions:** run `:LlamaStatus`, verify port 8012, check `curl`, and
  make sure the plugin is enabled after its first lazy load.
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
