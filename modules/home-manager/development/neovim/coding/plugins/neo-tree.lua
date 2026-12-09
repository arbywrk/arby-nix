require("neo-tree").setup({
  use_popups_for_input = false,
  filesystem = {
    window = {
      position = "right",
      mappings = {
        -- The key that opens it (core/keymaps.lua) also closes it.
        ["<leader>\\"] = "close_window",
      },
    },
    -- group_empty_dirs = true,
    follow_current_file = {
      enabled = true,
    },
  },
})
