-- Debugging via nvim-dap (Debug Adapter Protocol).
--
-- External adapters are installed by scripts/install-debug-adapters.sh:
--   JS/TS : ~/.local/share/js-debug        (microsoft/vscode-js-debug),
--             run by plain node (v22.6+ strips TS types natively)
--   C/C++/Rust : ~/.local/share/codelldb   (vadimcn/codelldb)
--   Python: debugpy (pip3 install --user debugpy)
--   C#    : ~/.local/share/netcoredbg      (Samsung/netcoredbg)
--
-- Missing adapters are skipped silently, so this file is safe to load on
-- machines where scripts/install-debug-adapters.sh has not been run yet.
--
-- Keys (F5 is compile_and_run, so F6+ are debug):
--   <F6>    continue / start        <F9>  toggle breakpoint
--   <F10>   step over               <F11> step into
--   <S-F11> step out
--   <leader>K  evaluate expression under cursor (visual: selection)
--   <leader>x  terminate session
--
-- Leader alternatives (muscle-memory experiment; F-keys above still work):
--   <leader>b  toggle breakpoint    <leader>B  conditional breakpoint
--   <leader>O  step over            <leader>I  step into
--   <leader>U  step out (up the call stack)

local js_debug = vim.fn.expand("~/.local/share/js-debug/src/dapDebugServer.js")
local codelldb = vim.fn.expand("~/.local/share/codelldb/extension/adapter/codelldb")
local netcoredbg = vim.fn.expand("~/.local/share/netcoredbg/netcoredbg")

---@param path string
---@return boolean
local function exists(path)
    return vim.uv.fs_stat(path) ~= nil
end

---@return boolean
local function has_debugpy()
    if vim.fn.executable("python3") ~= 1 then
        return false
    end
    vim.fn.system({ "python3", "-c", "import debugpy" })
    return vim.v.shell_error == 0
end

return {
    "mfussenegger/nvim-dap",

    -- lazy-load on first debug key (consistent with fzf/neotree/undotree)
    keys = {
        { "<F6>", function() require("dap").continue() end, desc = "Debug: continue" },
        { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
        { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
        { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
        { "<S-F11>", function() require("dap").step_out() end, desc = "Debug: step out" },
        { "<leader>b", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
        { "<leader>B", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Debug: conditional breakpoint" },
        { "<leader>O", function() require("dap").step_over() end, desc = "Debug: step over" },
        { "<leader>I", function() require("dap").step_into() end, desc = "Debug: step into" },
        { "<leader>U", function() require("dap").step_out() end, desc = "Debug: step out" },
        { "<leader>K", function() require("dap.ui.widgets").hover() end, mode = { "n", "v" }, desc = "Debug: evaluate expression" },
        { "<leader>x", function() require("dap").terminate() end, desc = "Debug: terminate" },
    },

    config = function()
        local dap = require("dap")

        vim.fn.sign_define("DapBreakpoint", {
            text = "●",
            texthl = "DiagnosticError",
        })

        -----------------------------------------------------------------------
        -- JavaScript / TypeScript (vscode-js-debug, plain node)
        -----------------------------------------------------------------------

        if exists(js_debug) then
            dap.adapters["pwa-node"] = {
                type = "server",
                host = "localhost",
                port = "${port}",
                executable = {
                    command = "node",
                    args = { js_debug, "${port}" },
                },
            }

            for _, lang in ipairs({ "javascript", "typescript" }) do
                dap.configurations[lang] = {
                    {
                        type = "pwa-node",
                        request = "launch",
                        name = "Debug current file (node)",
                        program = "${file}",
                        cwd = "${workspaceFolder}",
                    },
                }
            end
        end

        -----------------------------------------------------------------------
        -- C / C++ / Rust (codelldb)
        -----------------------------------------------------------------------

        if exists(codelldb) then
            dap.adapters.codelldb = {
                type = "server",
                host = "127.0.0.1",
                port = "${port}",
                executable = {
                    command = codelldb,
                    args = { "--port", "${port}" },
                },
            }

            -- compile_and_run already builds with -g next to the source
            -- file, so default to that path.
            local function pick_executable()
                local stem = vim.fn.expand("%:p:r")
                return vim.fn.input("Path to executable: ", stem, "file")
            end

            local codelldb_launch = {
                {
                    type = "codelldb",
                    request = "launch",
                    name = "Debug executable (codelldb)",
                    program = pick_executable,
                    cwd = "${workspaceFolder}",
                    stopOnEntry = false,
                },
            }

            dap.configurations.c = codelldb_launch
            dap.configurations.cpp = codelldb_launch
            dap.configurations.rust = {
                {
                    type = "codelldb",
                    request = "launch",
                    name = "Debug cargo binary (codelldb)",
                    program = function()
                        return vim.fn.input(
                            "Path to executable: ",
                            vim.fn.getcwd() .. "/target/debug/",
                            "file"
                        )
                    end,
                    cwd = "${workspaceFolder}",
                    stopOnEntry = false,
                },
            }
        end

        -----------------------------------------------------------------------
        -- Python (debugpy)
        -----------------------------------------------------------------------

        if has_debugpy() then
            dap.adapters.python = {
                type = "executable",
                command = "python3",
                args = { "-m", "debugpy.adapter" },
            }

            dap.configurations.python = {
                {
                    type = "python",
                    request = "launch",
                    name = "Debug current file",
                    program = "${file}",
                    cwd = "${workspaceFolder}",
                },
            }
        end

        -----------------------------------------------------------------------
        -- C# (netcoredbg) — run `dotnet build` first, then pick the .dll
        -----------------------------------------------------------------------

        if exists(netcoredbg) then
            dap.adapters.coreclr = {
                type = "executable",
                command = netcoredbg,
                args = { "--interpreter=vscode" },
            }

            dap.configurations.cs = {
                {
                    type = "coreclr",
                    request = "launch",
                    name = "Debug dll (netcoredbg)",
                    program = function()
                        return vim.fn.input(
                            "Path to dll: ",
                            vim.fn.getcwd() .. "/bin/Debug/",
                            "file"
                        )
                    end,
                },
            }
        end
    end,
}
