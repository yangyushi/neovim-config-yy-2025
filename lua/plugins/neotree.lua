return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  lazy = false, -- neo-tree will lazily load itself
  keys = {
    { "<leader>t", "<cmd>Neotree toggle<cr>", desc = "NeoTree" },
  },
  opts = {
    sources = { "filesystem", "buffers", "git_status" },
    -- Classic NERDTree behavior: close the tree (and quit Vim) when it's
    -- the last window left in the tab
    close_if_last_window = true,
    open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "Outline" },
    default_component_configs = {
      container = {
        -- Render complete lines so Vim can scroll them horizontally.
        -- The sidebar itself remains fixed because auto_expand_width is false.
        width = "fit_content",
        enable_character_fade = false,
      },
    },
    filesystem = {
      bind_to_cwd = false,
      follow_current_file = { enabled = false },
      use_libuv_file_watcher = true,
      filtered_items = {
          visible=true
      }
    },
    window = {
      width = 25,
      auto_expand_width = false,
      mappings = {
        ["o"] = { "toggle_node", nowait = true },
        -- necessary to remove small lag after pressing `o`
        ["oc"] = "noop",
        ["od"] = "noop",
        ["og"] = "noop",
        ["om"] = "noop",
        ["on"] = "noop",
        ["os"] = "noop",
        ["ot"] = "noop",
        -- Preserve native Vim navigation and horizontal scrolling.
        ["h"] = "none",
        ["l"] = "none",
        ["w"] = "none",
        ["z"] = "none",
        ["<space>"] = "none",
      },
    },
    -- Lock the sidebar width so it doesn't auto-expand when other
    -- windows open/close (Vim's 'equalalways' would resize it).
    -- Neo-tree only sets winfixwidth itself in one code path
    -- (unfocused open via nvim_open_win), so we cover the rest here.
    event_handlers = {
      {
        event = "neo_tree_window_after_open",
        handler = function(args)
          vim.wo[args.winid].winfixwidth = true
        end,
      },
    },
  }
}
