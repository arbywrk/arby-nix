local M = {}

function M.format_buffer()
  require("conform").format({ async = true, lsp_format = "fallback" })
end

function M.format_toggle_trim()
  vim.b.trim_on_save = vim.b.trim_on_save == false
  vim.notify("Trim on save: " .. (vim.b.trim_on_save and "ON" or "OFF"))
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("my-trim-on-save", { clear = true }),
  callback = function(event)
    if vim.b[event.buf].trim_on_save == false then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns silent! %s/\s\+$//e]])
    vim.cmd([[keeppatterns silent! %s/\n\+\%$//e]])
    vim.fn.winrestview(view)
  end,
})

return M
