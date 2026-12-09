local M = {}

-- typst-preview only announces stopping; this mirrors its message on start.
function M.toggle()
  local path = vim.api.nvim_buf_get_name(0)
  local starting = path ~= "" and require("typst-preview.servers").get(path) == nil

  vim.cmd("TypstPreviewToggle")

  if starting then
    vim.schedule(function()
      print("Preview started")
    end)
  end
end

return M
