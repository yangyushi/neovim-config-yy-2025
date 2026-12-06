#!/usr/bin/env bash
# Install the DAP debug adapters used by lua/plugins/dap.lua.
#
#   ./scripts/install-debug-adapters.sh [--force]
#
# Adapters are plain tools on disk (not Neovim plugins), installed into
# ${XDG_DATA_HOME:-~/.local/share}. Idempotent: existing installs are
# skipped unless --force is given. Safe to re-run after pulling dotfiles
# onto a new machine.

set -euo pipefail

DEST="${XDG_DATA_HOME:-$HOME/.local/share}"
FORCE=false
[[ "${1:-}" == "--force" ]] && FORCE=true

OS="$(uname -s)"    # Linux | Darwin
ARCH="$(uname -m)"  # x86_64 | aarch64 | arm64

need() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "!! missing required tool: $1" >&2
        exit 1
    }
}

# Print the download URL of the latest release asset matching a regex.
#   latest_asset <github-repo> <asset-regex>
latest_asset() {
    curl -sf "https://api.github.com/repos/$1/releases/latest" |
        grep -o '"browser_download_url": *"[^"]*"' |
        cut -d'"' -f4 |
        grep -E "$2" |
        head -1
}

# fresh <path>: true if the path should be (re)installed
fresh() {
    $FORCE || [[ ! -e "$1" ]]
}

need curl
need tar
mkdir -p "$DEST"

# ---------------------------------------------------------------------------
# JS / TS: vscode-js-debug  ->  $DEST/js-debug
# ---------------------------------------------------------------------------
if fresh "$DEST/js-debug/src/dapDebugServer.js"; then
    need node
    url="$(latest_asset microsoft/vscode-js-debug 'js-debug-dap-.*\.tar\.gz$')"
    echo ">> js-debug: $url"
    rm -rf "$DEST/js-debug"
    curl -sfL "$url" | tar xz -C "$DEST"   # archive contains ./js-debug
else
    echo "== js-debug already installed"
fi

# ---------------------------------------------------------------------------
# C / C++ / Rust: codelldb  ->  $DEST/codelldb
# ---------------------------------------------------------------------------
case "$OS-$ARCH" in
    Linux-x86_64)  cl_re='linux-x64\.vsix$'  ;;
    Linux-aarch64) cl_re='linux-arm64\.vsix$' ;;
    Darwin-arm64|Darwin-aarch64) cl_re='darwin-arm64\.vsix$' ;;
    Darwin-x86_64) cl_re='darwin-x64\.vsix$'  ;;
    *) cl_re='' ;;
esac

if [[ -z "$cl_re" ]]; then
    echo "!! codelldb: no prebuilt asset for $OS-$ARCH, skipping"
elif fresh "$DEST/codelldb/extension/adapter/codelldb"; then
    need unzip
    url="$(latest_asset vadimcn/codelldb "$cl_re")"
    echo ">> codelldb: $url"
    rm -rf "$DEST/codelldb"
    mkdir -p "$DEST/codelldb"
    tmp="$(mktemp)"
    curl -sfL "$url" -o "$tmp"
    unzip -q "$tmp" -d "$DEST/codelldb"   # vsix is a zip with extension/ inside
    rm -f "$tmp"
    chmod +x "$DEST/codelldb/extension/adapter/codelldb"
else
    echo "== codelldb already installed"
fi

# ---------------------------------------------------------------------------
# C#: netcoredbg  ->  $DEST/netcoredbg
# ---------------------------------------------------------------------------
case "$OS-$ARCH" in
    Linux-x86_64)   nc_re='linux-amd64\.tar\.gz$'  ;;
    Linux-aarch64)  nc_re='linux-arm64\.tar\.gz$'  ;;
    Darwin-x86_64)  nc_re='osx-amd64\.tar\.gz$'    ;;
    Darwin-arm64|Darwin-aarch64) nc_re='osx-arm64\.tar\.gz$' ;;
    *) nc_re='' ;;
esac

if [[ -z "$nc_re" ]]; then
    echo "!! netcoredbg: no prebuilt asset for $OS-$ARCH, skipping"
elif fresh "$DEST/netcoredbg/netcoredbg"; then
    url="$(latest_asset Samsung/netcoredbg "$nc_re")"
    echo ">> netcoredbg: $url"
    rm -rf "$DEST/netcoredbg"
    mkdir -p "$DEST/netcoredbg"
    curl -sfL "$url" | tar xz -C "$DEST/netcoredbg" --strip-components=1
    chmod +x "$DEST/netcoredbg/netcoredbg"
else
    echo "== netcoredbg already installed"
fi

# ---------------------------------------------------------------------------
# Python: debugpy (pip user install)
# ---------------------------------------------------------------------------
if python3 -c 'import debugpy' 2>/dev/null && ! $FORCE; then
    echo "== debugpy already installed"
elif command -v python3 >/dev/null 2>&1; then
    echo ">> debugpy: pip3 install --user debugpy"
    python3 -m pip install --user --quiet debugpy
else
    echo "!! python3 not found, skipping debugpy"
fi

echo
echo "Done. Adapters live in: $DEST"
echo "Missing/skipped adapters are ignored by lua/plugins/dap.lua."
