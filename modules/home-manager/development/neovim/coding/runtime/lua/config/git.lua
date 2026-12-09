-- Gitsigns actions that need more than a direct call (bound in
-- core/keymaps.lua). Destructive ones ask for confirmation first.
local M = {}

local function gitsigns()
  return require("gitsigns")
end

local function confirmed(message)
  return vim.fn.confirm(message, "&Yes\n&No", 2) == 1
end

-- Line range of the current visual selection.
local function selection()
  return { vim.fn.line("."), vim.fn.line("v") }
end

-- In a diff window, ]c / [c already jump between changes; use those there.
function M.next_hunk()
  if vim.wo.diff then
    vim.cmd.normal({ "]c", bang = true })
  else
    gitsigns().nav_hunk("next")
  end
end

function M.prev_hunk()
  if vim.wo.diff then
    vim.cmd.normal({ "[c", bang = true })
  else
    gitsigns().nav_hunk("prev")
  end
end

function M.stage_selection()
  gitsigns().stage_hunk(selection())
end

function M.stage_buffer()
  if confirmed("Stage every change in this file?") then
    gitsigns().stage_buffer()
  end
end

function M.reset_hunk()
  if confirmed("Discard this hunk?") then
    gitsigns().reset_hunk()
  end
end

function M.reset_selection()
  if confirmed("Discard selected lines?") then
    gitsigns().reset_hunk(selection())
  end
end

function M.reset_buffer()
  if confirmed("Discard ALL unstaged changes in this file?") then
    gitsigns().reset_buffer()
  end
end

function M.blame_full()
  gitsigns().blame_line({ full = true })
end

function M.diff_head()
  gitsigns().diffthis("@")
end

return M
