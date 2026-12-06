return {
  "saghen/blink.cmp",
  version = "1.*",
  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      preset = "none",
      -- TAB cycles through items, S-TAB goes backwards
      ["<Tab>"] = { "select_next", "fallback" },
      ["<S-Tab>"] = { "select_prev", "fallback" },
      -- CR confirms the selected item, plain newline otherwise
      ["<CR>"] = { "accept", "fallback" },
      -- Esc confirms the selected item first (same as CR), exits insert
      -- mode if the popup is not open
      ["<Esc>"] = { "accept", "fallback" },
    },
    completion = {
      menu = { auto_show = true },
      documentation = { auto_show = true },
      list = { selection = { preselect = false, auto_insert = true } },
    },
    sources = { default = { "lsp", "path", "buffer" } },
  },
  opts_extend = { "sources.default" },
}
