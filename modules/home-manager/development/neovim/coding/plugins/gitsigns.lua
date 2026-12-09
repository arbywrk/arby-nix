-- gutter git-diff signs, hunk staging/reset, inline blame. Setup options:
-- https://github.com/lewis6991/gitsigns.nvim#customization
require("gitsigns").setup({
  ----------------------------------------------------------------------
  -- Signs
  ----------------------------------------------------------------------

  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },

  signcolumn = true,
  numhl = false,
  linehl = false,
  word_diff = false,

  ----------------------------------------------------------------------
  -- Blame
  ----------------------------------------------------------------------

  current_line_blame = false,

  current_line_blame_opts = {
    delay = 300,
    virt_text_pos = "eol",
    ignore_whitespace = true,
  },

  current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> • <summary>",

  ----------------------------------------------------------------------
  -- Preview
  ----------------------------------------------------------------------

  preview_config = {
    border = "rounded",
    style = "minimal",
  },

  -- Hunk keymaps are buffer-local, defined in core/keymaps.lua.
  on_attach = function(bufnr)
    require("core.keymaps").gitsigns(bufnr)
  end,
})
