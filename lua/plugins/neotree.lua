-- Neo-tree cannot close Vim's last window, so when the tree is the only
-- window left in a tab, "closing" it (`q`, <leader>t, `:Neotree close|toggle`)
-- would either quit Neovim or leave an empty [No Name] window behind. Treat
-- those closes as no-ops instead and keep the tree on screen.
local tree_is_only_window = function()
  local normal_wins = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    -- Empty `relative` means a regular window, not a float/popup.
    if vim.api.nvim_win_get_config(win).relative == "" then
      normal_wins[#normal_wins + 1] = win
    end
  end
  return #normal_wins == 1
    and vim.bo[vim.api.nvim_win_get_buf(normal_wins[1])].filetype == "neo-tree"
end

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
  config = function(_, opts)
    require("neo-tree").setup(opts)
    -- Re-create `:Neotree` so <leader>t and `:Neotree close` get the same
    -- "never close the last window" guard as the `q` mapping below.
    local nt_command = require("neo-tree.command")
    vim.api.nvim_create_user_command("Neotree", function(ctx)
      local action = ctx.fargs[1]
      if (action == "close" or action == "toggle") and tree_is_only_window() then
        return
      end
      nt_command._command(unpack(ctx.fargs))
    end, {
      nargs = "*",
      complete = "custom,v:lua.require'neo-tree.command'.complete_args",
      force = true,
    })
  end,
  opts = {
    sources = { "filesystem", "buffers", "git_status" },
    -- Keep the tree alive when every other window in the tab is closed. With
    -- true, quitting a file opened from the tree left Neo-tree as the last
    -- window, so it closed itself and ran `q!`, killing Neovim.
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
        -- `q` normally just runs close_window; keep that, except when the tree
        -- is the only window and Vim would refuse to close it anyway.
        ["q"] = {
          desc = "close_window",
          command = function(state)
            if tree_is_only_window() then
              return
            end
            require("neo-tree.sources.common.commands").close_window(state)
          end,
        },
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
