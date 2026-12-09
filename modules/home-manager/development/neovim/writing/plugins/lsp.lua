-- tinymist: diagnostics, completion and formatting (typstyle is built in).
-- Settings: https://github.com/Myriad-Dreamin/tinymist/blob/main/editors/neovim/README.md
require("core.lsp").enable({
  tinymist = {
    settings = {
      formatterMode = "typstyle",
    },
  },
})
