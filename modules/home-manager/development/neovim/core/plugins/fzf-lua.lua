-- Setup options: https://github.com/ibhagwan/fzf-lua#customization
local fzf = require("fzf-lua")

fzf.setup({
  "default-title",

  fzf_colors = true,

  winopts = {
    height = 0.90,
    width = 0.90,
    row = 0.35,
    col = 0.50,
    border = "rounded",

    preview = {
      layout = "vertical",
      vertical = "right:55%",
      scrollbar = "float",
    },
  },

  files = {
    git_icons = true,
    cwd_prompt = false,
  },

  grep = {
    rg_glob = true,
    hidden = true,
    actions = {
      ["ctrl-g"] = false,
      ["ctrl-f"] = { fzf.actions.grep_lgreap },
    },
  },

  lsp = {
    workspace_symbols = {
      actions = {
        ["ctrl-g"] = false,
        ["ctrl-f"] = { fzf.actions.sym_lsym },
      },
    },
  },

  git = {
    files = {
      prompt = "Git Files❯ ",
    },
    status = {
      preview_pager = "delta --width=$FZF_PREVIEW_COLUMNS",
    },
  },

  keymap = {
    builtin = {
      ["<C-d>"] = "preview-page-down",
      ["<C-u>"] = "preview-page-up",
      ["<C-h>"] = "toggle-help",
    },

    fzf = {
      -- Navigation
      ["ctrl-j"] = "down",
      ["ctrl-k"] = "up",
      ["tab"] = "down",
      ["shift-tab"] = "up",

      ["ctrl-n"] = "down",
      ["ctrl-p"] = "up",

      -- Preview
      ["ctrl-f"] = "preview-page-down",
      ["ctrl-b"] = "preview-page-up",

      -- Multi-select
      ["alt-j"] = "toggle+down",
      ["alt-k"] = "toggle+up",

      -- Preview
      ["alt-p"] = "toggle-preview",

      -- History
      ["ctrl-r"] = "toggle-sort",

      -- Accept
      ["enter"] = "accept",
    },
  },
})

fzf.register_ui_select()
