local lint = require("lint")
lint.linters_by_ft = {
  json = { "jq" }, -- json_tool needs a python on PATH; jq comes from packages.nix
  sh = { "shellcheck" },
  bash = { "shellcheck" },
}

local lint_augroup = vim.api.nvim_create_augroup("my-lint", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  group = lint_augroup,
  callback = function()
    if vim.opt_local.modifiable:get() then
      lint.try_lint()
    end
  end,
})
