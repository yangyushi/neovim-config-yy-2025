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
    -- Keep the tree alive when every other window in the tab is closed.
    -- With true, quitting a file opened from the tree leaves Neo-tree as the
    -- last window, so it closes itself and runs `q!`, killing Neovim.
    -- Quitting the tree itself (q) still quits Vim when it is the last window.
    close_if_last_window = false,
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
      {
        -- `close_if_last_window = false` above stops a file close from
        -- killing Neovim, but it also means Vim refuses to close the tree
        -- when it is the only window, leaving an empty one behind. Restore
        -- the NERDTree behavior here instead: closing the tree as the last
        -- window quits Vim (`:quit`, so modified buffers still block it).
        event = "neo_tree_window_after_close",
        handler = function(args)
          if args.position == "current" then
            return
          end
          -- The window is only really gone if Vim closed it; when the tree
          -- is the last window the close is refused (E444) and the winid
          -- stays valid.
          if not args.winid or not vim.api.nvim_win_is_valid(args.winid) then
            return
          end
          local tabid = args.tabid
          if not tabid or not vim.api.nvim_tabpage_is_valid(tabid) then
            tabid = vim.api.nvim_get_current_tabpage()
          end
          if #vim.api.nvim_tabpage_list_wins(tabid) ~= 1 then
            return
          end
          vim.schedule(function()
            pcall(vim.cmd, "quit")
          end)
        end,
      },
    },
  }
}
