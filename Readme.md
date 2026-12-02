# My NeoVim Configuration

It's 2025 now and I finally decided to try something other than Vim.

## How to "install" it

For Linux and macOS users, please execute the following commands

```sh
mkdir -p $HOME/.config
git clone https://github.com/yangyushi/neovim-config-yy-2025.git $HOME/.config/nvim
```

For windows users, please execute the following commands

```sh
git clone https://github.com/yangyushi/neovim-config-yy-2025.git %LOCALAPPDATA%\nvim
```
Use command `:Lazy` to inspect plugin status

## Documentation

The [documentation index](doc/README.md) links to task-oriented guides for
complex plugins, with particular attention to hard-to-remember workflows and
edge cases:

- [Neogit](doc/neogit.md): partial staging, commit inspection, fixups, rebases,
  cherry-picks, reverse/revert, stashes, and worktrees.
- [Diffview](doc/diffview.md): revision syntax, file/line history, stash
  inspection, index editing, and merge conflicts.
- [Neo-tree](doc/neo-tree.md): filesystem, buffer, and Git sources.
- [nvim-lspconfig](doc/nvim-lspconfig.md): server setup, navigation,
  diagnostics, completion, and language-specific caveats.
- [fzf-lua](doc/fzf-lua.md): file-name search, live content search, picker
  actions, and filtering.

The index also includes a cheatsheet for smaller plugins and built-in mappings.

The leader key is **Space**. Common entry points are:

| Task | Mapping |
|---|---|
| Toggle the file tree | `<leader>t` |
| Find files by name with fzf-lua | `<leader>f` |
| Search file contents with fzf-lua | `<leader>x` |
| Open Git status with Neogit | `<leader>g` |
| Toggle the symbol outline | `<leader>a` |
| Toggle undo history | `<leader>u` |
| Compile and run the current file | `<F5>` |

## External tools

The configuration loads without these tools. Install `fzf` and ripgrep for
fzf-lua search, and only the language servers and providers you need.

| Tool | What it enables |
|---|---|
| [fzf](https://github.com/junegunn/fzf) | required by fzf-lua for file and content search |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | full-text search with `<leader>x`; also used to list files when available |
| [luarocks](https://luarocks.org/) | Lua-rock plugins via lazy.nvim |
| [clangd](https://clangd.llvm.org/) | LSP for C / C++ |
| [pylsp](https://github.com/python-lsp/python-lsp-server) | LSP for Python |
| [lua-language-server](https://github.com/LuaLS/lua-language-server) | LSP for Lua |
| [rust-analyzer](https://rust-analyzer.github.io/) | LSP for Rust |
| [typescript](https://www.typescriptlang.org/) (v7+) | LSP for JavaScript / TypeScript (native binary, `tsc --lsp`) |
| [roslyn-language-server](https://github.com/dotnet/roslyn) | LSP for C# |
| [pynvim](https://github.com/neovim/pynvim) | Python plugin provider |
| [neovim (npm)](https://www.npmjs.com/package/neovim) | Node.js plugin provider |
| [Nerd Font](https://www.nerdfonts.com/font-downloads) | icons in the file tree and fzf-lua |

> **Note:** JavaScript / TypeScript language features come from TypeScript 7's
> native compiler, which runs as an LSP server (`tsc --lsp --stdio`). Install
> `typescript@7` globally, or rely on a project's own `node_modules/.bin/tsc`
> when it is version 7 or newer. Projects on TypeScript 6 or older are not
> served.

### Installing via package managers

#### Debian / Ubuntu

```sh
sudo apt install fzf ripgrep luarocks clangd lua-language-server python3-pylsp python3-pynvim
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
bash -c "$(curl -fsSL https://raw.githubusercontent.com/ryanoasis/nerd-fonts/HEAD/install.sh)" -- FiraCode
```

> **Note:** `lua-language-server` is not packaged in Debian 13 (trixie), so
> `apt install` fails there. Grab the pre-built tarball from the
> [releases page](https://github.com/LuaLS/lua-language-server/releases),
> extract it (e.g. to `~/.local/lib/lua-language-server`) and link
> `bin/lua-language-server` onto `$PATH` (e.g. into `~/.local/bin`).

#### Arch Linux

```sh
sudo pacman -S fzf ripgrep luarocks clang lua-language-server python-lsp-server python-pynvim dotnet-sdk
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
bash -c "$(curl -fsSL https://raw.githubusercontent.com/ryanoasis/nerd-fonts/HEAD/install.sh)" -- FiraCode
```

(`clang` ships `clangd`; `python-lsp-server` provides the `pylsp` executable.)

#### Fedora

```sh
sudo dnf install fzf ripgrep luarocks clang-tools-extra lua-language-server python3-pylsp python3-pynvim dotnet-sdk-9.0
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
bash -c "$(curl -fsSL https://raw.githubusercontent.com/ryanoasis/nerd-fonts/HEAD/install.sh)" -- FiraCode
```

> **Note:** `lua-language-server` may require enabling a COPR repository on older releases.
> Check [copr.fedorainfracloud.org](https://copr.fedorainfracloud.org/) or use the upstream binary.

#### macOS (Homebrew)

```sh
brew install fzf ripgrep luarocks llvm lua-language-server dotnet
pip3 install python-lsp-server pynvim
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
brew install --cask font-fira-code-nerd-font
```

Add LLVM's `bin` directory to `$PATH` so that `clangd` is found:

```sh
echo 'export PATH="$(brew --prefix llvm)/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

#### Windows (Scoop)

```powershell
scoop install fzf ripgrep luarocks llvm lua-language-server dotnet-sdk
pip install python-lsp-server pynvim
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
scoop bucket add nerd-fonts; scoop install FiraCode-NF
```

`clangd` is bundled with `llvm`. If you use [Chocolatey](https://chocolatey.org/) instead:

```powershell
choco install fzf ripgrep llvm lua-language-server dotnet-sdk
pip install python-lsp-server pynvim
npm install -g neovim typescript@7
dotnet tool install --global roslyn-language-server --prerelease
winget install --id DEVCOM.FiraCodeNerdFont
```

> **Note:** `luarocks` for Windows can be downloaded from the
> [luarocks.org](https://luarocks.org/releases/) releases page if it is not
> available through your package manager.
