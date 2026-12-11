local M = {}

local function wrap(text, width)
  local lines = {}
  local line = ""

  for word in text:gmatch("%S+") do
    if line == "" then
      line = word
    elseif vim.fn.strdisplaywidth(line) + vim.fn.strdisplaywidth(word) + 1 <= width then
      line = line .. " " .. word
    else
      table.insert(lines, line)
      line = word
    end
  end

  table.insert(lines, line)
  return table.concat(lines, "\n")
end

local function format_lines(diagnostic)
  local width = vim.api.nvim_win_get_width(0) - diagnostic.col - 10
  return wrap(diagnostic.message, math.max(width, 30))
end

local styles = {
  below = {
    virtual_lines = { current_line = true, format = format_lines },
    virtual_text = false,
    underline = true,
    signs = true,
  },
  inline = {
    virtual_lines = false,
    virtual_text = true,
    underline = true,
    signs = true,
  },
  squiggly = {
    virtual_lines = false,
    virtual_text = false,
    underline = true,
    signs = true,
  },
  zen = {
    virtual_lines = false,
    virtual_text = false,
    underline = false,
    signs = false,
  },
}

local order = { "below", "inline", "squiggly" }

local current = "squiggly"
local before_zen = nil -- which style to restore when zen ends

local function apply(name)
  current = name
  vim.diagnostic.config(styles[name])
end

function M.cycle_style()
  if current == "zen" then
    vim.notify("Can't cycle in zen mode", vim.log.levels.WARN)
    return
  end

  for i, style in ipairs(order) do
    if style == current then
      apply(order[i % #order + 1])
      vim.notify(("Current diagnostic style: %s"):format(current), vim.log.levels.INFO)
      break
    end
  end
end

function M.toggle_zen_style()
  if current ~= "zen" then
    before_zen = current
    apply("zen")
  else
    apply(before_zen)
  end
end

local function undercurl()
  for _, level in ipairs({ "Error", "Warn", "Info", "Hint" }) do
    local color = vim.api.nvim_get_hl(0, { name = "Diagnostic" .. level, link = false }).fg
    vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. level, { undercurl = true, sp = color })
  end
end

undercurl()

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("my-diagnostic-undercurl", { clear = true }),
  callback = undercurl,
})

apply(current)

return M
