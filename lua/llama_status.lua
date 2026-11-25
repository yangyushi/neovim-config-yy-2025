local M = {
    server = "checking",
    model = "unknown",
    polling = false,
    timer = nil,
}

local function target()
    local config = vim.g.llama_config or {}
    local fim_endpoint = config.endpoint_fim or "http://127.0.0.1:8012/infill"
    local base = fim_endpoint:gsub("/infill$", "")
    return base .. "/v1/models", config.model_fim or ""
end

local highlights = {
    off = "LlamaFimOff",
    on = "LlamaFimOn",
    ready = "LlamaFimOn",
    manual = "LlamaFimManual",
    loading = "LlamaFimLoading",
    idle = "LlamaFimLoading",
    checking = "LlamaFimLoading",
    offline = "LlamaFimOffline",
}

local function set_highlights()
    vim.api.nvim_set_hl(0, "LlamaFimOff", { link = "Comment", default = true })
    vim.api.nvim_set_hl(0, "LlamaFimOn", { link = "DiagnosticOk", default = true })
    vim.api.nvim_set_hl(0, "LlamaFimManual", { link = "DiagnosticInfo", default = true })
    vim.api.nvim_set_hl(0, "LlamaFimLoading", { link = "DiagnosticWarn", default = true })
    vim.api.nvim_set_hl(0, "LlamaFimOffline", { link = "DiagnosticError", default = true })
end

local function poll()
    if M.polling or vim.fn.executable("curl") ~= 1 then
        if vim.fn.executable("curl") ~= 1 then
            M.server = "offline"
        end
        return
    end

    M.polling = true
    local endpoint, model_name = target()
    vim.system({ "curl", "--silent", "--max-time", "2", endpoint }, { text = true }, function(result)
        vim.schedule(function()
            M.polling = false

            if result.code ~= 0 then
                M.server = "offline"
                M.model = "unknown"
            else
                local ok, response = pcall(vim.json.decode, result.stdout)
                M.server = ok and "online" or "offline"
                M.model = "unknown"

                if ok and model_name == "" then
                    M.model = "loaded"
                elseif ok then
                    for _, model in ipairs(response.data or {}) do
                        if model.id == model_name then
                            M.model = vim.tbl_get(model, "status", "value") or "loaded"
                            break
                        end
                    end
                end
            end

            vim.cmd("redrawstatus")
        end)
    end)
end

local function enabled()
    return vim.fn.exists("#llama#InsertLeavePre") == 1
end

function M.component()
    local state = "off"

    if enabled() then
        local auto_fim = vim.g.llama_config and vim.g.llama_config.auto_fim
        if auto_fim == false or auto_fim == 0 then
            state = "manual"
        elseif M.server == "offline" then
            state = "offline"
        elseif M.model == "loading" then
            state = "loading"
        elseif M.model ~= "loaded" then
            state = M.server == "checking" and "checking" or "idle"
        elseif vim.fn.exists("*llama#is_fim_hint_shown") == 1 and vim.fn["llama#is_fim_hint_shown"]() == 1 then
            state = "ready"
        else
            state = "on"
        end
    end

    return string.format("%%#%s# FIM %s %%*", highlights[state], state:upper())
end

function M.setup()
    set_highlights()
    vim.o.statusline = "%<%f %h%m%r%=%{%v:lua.require'llama_status'.component()%} %l:%c %p%%"

    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("LlamaFimStatus", { clear = true }),
        callback = set_highlights,
    })

    if M.timer then
        return
    end

    poll()
    M.timer = vim.uv.new_timer()
    M.timer:start(2000, 2000, vim.schedule_wrap(poll))

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = "LlamaFimStatus",
        callback = function()
            M.timer:stop()
            M.timer:close()
            M.timer = nil
        end,
    })
end

return M
