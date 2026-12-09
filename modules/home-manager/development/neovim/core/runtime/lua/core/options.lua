local options = {
  termguicolors = true, -- Keep colorschemes consistent with modern terminals.
  number = true, -- Anchor navigation with absolute line numbers.
  relativenumber = true, -- Make jump counts fast without losing position context.
  mouse = "a", -- Allow split resizing and scroll support when needed.
  showmode = false, -- Lualine already reports the current mode.
  cmdheight = 0,
  breakindent = true, -- Preserve indentation when wrapped text spills.
  undofile = true, -- Keep undo history across restarts.

  wrap = false,

  -- Stay forgiving for lowercase searches while preserving exact-match escapes.
  ignorecase = true,
  smartcase = true,

  -- Reserve the diagnostics column to avoid text shifting.
  signcolumn = "yes",

  -- Make diagnostics and CursorHold reactions feel snappier.
  updatetime = 250,

  -- Show which-key hints sooner without making mappings twitchy.
  timeoutlen = 300,

  -- Open new panes where they least disrupt the current layout.
  splitright = true,
  splitbelow = true,

  -- Surface stray whitespace without filling the screen with markers:
  -- leading indentation gets a thin guide, trailing/non-breaking spaces
  -- get a dot, real tab characters (rare, expandtab is on below) get an
  -- arrow. Inter-word spaces stay invisible -- marking those too is the
  -- classic eyesore this is avoiding.
  list = true,
  listchars = { tab = "→ ", trail = "·", nbsp = "␣", leadmultispace = "┊   " },
  tabstop = 2,
  shiftwidth = 2,
  softtabstop = 2,
  expandtab = true,

  -- Preview substitutions in a split before they are applied.
  inccommand = "split",

  -- Keep the active line easy to track.
  cursorline = true,

  -- Avoid parking the cursor against the screen edge.
  scrolloff = 10,

  -- Disable swapfile, they are really anoying
  swapfile = false,

  -- Allow trusted per-project .nvim.lua/.nvimrc/.exrc files (see :h 'exrc').
  -- First encounter in a directory prompts :trust; the decision is hashed
  -- and persisted, so untrusted/edited files never execute silently.
  exrc = true,
}

for k, v in pairs(options) do
  vim.opt[k] = v
end

-- Defer clipboard setup so startup stays cheap in terminal-only sessions.
vim.schedule(function()
  vim.opt.clipboard = "unnamedplus"
end)

-- Full error text under the cursor's line only: end-of-line text would run
-- off-screen on long unwrapped lines.
vim.diagnostic.config({ virtual_lines = { current_line = true } })

-- Briefly highlight yanked text (try `yap`).
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("user-highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
