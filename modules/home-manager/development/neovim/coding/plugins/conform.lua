-- What <leader>fb (core/keymaps.lua) runs per filetype: real formatter
-- binaries, mostly from neovim/packages.nix (rustfmt and zigfmt need the
-- project's toolchain on PATH). Nothing formats on save; core/format.lua
-- only trims whitespace there. Setup options:
-- https://github.com/stevearc/conform.nvim#setup

-- Fall back to 2-space indents only when the project has no style config of
-- its own -- CLI flags would override it otherwise.
local function unless_configured(config_files, fallback_args)
  return function(_, ctx)
    if vim.fs.find(config_files, { upward = true, path = ctx.dirname })[1] then
      return {}
    end
    return fallback_args
  end
end

require("conform").setup({
  notify_on_error = false,
  formatters = {
    stylua = {
      prepend_args = unless_configured(
        { "stylua.toml", ".stylua.toml", ".editorconfig" },
        { "--indent-type", "Spaces", "--indent-width", "2" }
      ),
    },
    -- Layout only (not `fix`'s lint rewrites), and also outside projects
    -- with a .sqlfluff -- the user-wide one in ~/.config/sqlfluff applies.
    sqlfluff = {
      args = { "format", "-" },
      require_cwd = false,
    },
    -- Replaces conform's default args, which use the buffer's shiftwidth.
    shfmt = {
      args = function(_, ctx)
        return vim.list_extend(
          { "-filename", "$FILENAME" },
          unless_configured({ ".editorconfig" }, { "-i", "2" })(_, ctx)
        )
      end,
    },
  },
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt" },
    python = { "ruff_format" },
    zig = { "zigfmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    nix = { "nixfmt" },
    toml = { "taplo" },
    json = { "jq" },
    sql = { "sqlfluff" },
    -- Any other filetype (e.g. C/C++ via clangd): the LSP's formatter if
    -- one is attached, otherwise just trim trailing whitespace.
    ["_"] = { "trim_whitespace", lsp_format = "prefer" },
  },
  -- A listed formatter that isn't installed falls back to the LSP's.
  default_format_opts = { lsp_format = "fallback" },
})
