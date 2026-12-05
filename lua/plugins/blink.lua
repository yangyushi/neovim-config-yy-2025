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
      -- Esc closes the popup first, exits insert mode otherwise
      ["<Esc>"] = { "cancel", "fallback" },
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
