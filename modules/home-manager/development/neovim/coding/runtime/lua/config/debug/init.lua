-- Registry for per-project debug targets.
--
-- A trusted project-local `.nvim.lua` (see :h 'exrc') calls
-- require("config.debug").register_target({...}) to add itself. Nothing
-- reads this list until dap.configurations.c/cpp are built, so registration
-- order relative to plugin loading doesn't matter.

local M = {}

local targets = {}

function M.register_target(target)
  table.insert(targets, target)
end

function M.targets()
  return targets
end

-----------------------------------------------------------------------
-- Actions (bound in core/keymaps.lua). Requires happen inside, so a
-- project's .nvim.lua can require this registry without loading nvim-dap.
-----------------------------------------------------------------------

local function has_breakpoints()
  for _, buffer_breakpoints in pairs(require("dap.breakpoints").get()) do
    if #buffer_breakpoints > 0 then
      return true
    end
  end

  return false
end

-- Starts or continues a session; asks first when starting with no
-- breakpoints, since the program would just run to completion.
function M.continue()
  local dap = require("dap")

  if dap.session() == nil and not has_breakpoints() then
    if vim.fn.confirm("No breakpoints are set.\nRun anyway?", "&Yes\n&No", 2) ~= 1 then
      return
    end
  end

  dap.continue()
end

function M.select_executable()
  local util = require("config.debug.util")
  util.choose_program(true)
  vim.notify("Executable: " .. tostring(util.current_program()))
end

-- Launches one of the targets the project's .nvim.lua registered.
function M.select_target()
  if #targets == 0 then
    vim.notify("No debug targets registered for this project", vim.log.levels.WARN)
    return
  end

  vim.ui.select(targets, {
    prompt = "Debug target",
    format_item = function(target)
      return target.name or target.kind
    end,
  }, function(target)
    if not target then
      return
    end

    local kind = require("config.debug.kinds")[target.kind]
    if not kind then
      vim.notify(("Unknown debug target kind: %s"):format(tostring(target.kind)), vim.log.levels.WARN)
      return
    end

    require("dap").run(kind.build_configuration(target)[1])
  end)
end

return M
