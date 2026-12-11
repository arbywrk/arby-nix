-- All keybinding.
local M = {}

-- specs: { lhs, rhs, desc, mode = "n", <any other vim.keymap.set option> }
-- defaults: options for every spec in the list, e.g. { buffer = bufnr }.
local function bind(specs, defaults)
  for _, spec in ipairs(specs) do
    local opts = vim.tbl_extend("force", defaults or {}, { desc = spec[3] })
    for key, value in pairs(spec) do
      if type(key) == "string" then
        opts[key] = value
      end
    end

    local mode = opts.mode or "n"
    opts.mode = nil
    vim.keymap.set(mode, spec[1], spec[2], opts)
  end
end

-- The module if this profile has it, nil otherwise.
local function optional(name)
  local ok, module = pcall(require, name)
  return ok and module or nil
end

local groups = require("which-key").add
local fzf = require("fzf-lua")
local format = require("core.format")
local diagnostics = require("core.diagnostics")

------------------------------------------------------------------------
-- Editing
------------------------------------------------------------------------

bind({
  { "<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlight" },
  { "<C-d>", "<C-d>zz", "Half page down, centered" },
  { "<C-u>", "<C-u>zz", "Half page up, centered" },

  -- Off in normal mode; the debugger takes them over below.
  { "<Left>", "" },
  { "<Right>", "" },
  { "<Up>", "" },
  { "<Down>", "" },

  -- <C-\><C-n> is the built-in way out, but hard to guess.
  { "<Esc><Esc>", "<C-\\><C-n>", "Exit terminal mode", mode = "t" },
  { "w!!", "w !sudo tee > /dev/null %", "Write file with sudo", mode = "c" },

  { "<leader>q", vim.diagnostic.setloclist, "Diagnostics to [Q]uickfix list" },
  { "<leader>n", require("core.notifications").open, "[N]otification history" },
})

------------------------------------------------------------------------
-- Windows, buffers, tabs
------------------------------------------------------------------------

groups({
  { "<leader>w", group = "[W]indow" },
  { "<leader>b", group = "[B]uffer" },
})

bind({
  -- Ctrl+hjkl moves focus; Ctrl+Shift+hjkl moves the window itself, like
  -- zellij's MovePane. Shift only registers if the terminal reports it.
  { "<C-h>", "<C-w><C-h>", "Focus left window" },
  { "<C-l>", "<C-w><C-l>", "Focus right window" },
  { "<C-j>", "<C-w><C-j>", "Focus lower window" },
  { "<C-k>", "<C-w><C-k>", "Focus upper window" },
  { "<C-S-h>", "<C-w>H", "Move window to the far left" },
  { "<C-S-l>", "<C-w>L", "Move window to the far right" },
  { "<C-S-j>", "<C-w>J", "Move window to the bottom" },
  { "<C-S-k>", "<C-w>K", "Move window to the top" },

  -- Alt+hjkl resizes: h/l width, j/k height.
  { "<A-h>", "<cmd>vertical resize -2<CR>", "Narrower window" },
  { "<A-l>", "<cmd>vertical resize +2<CR>", "Wider window" },
  { "<A-j>", "<cmd>resize -2<CR>", "Shorter window" },
  { "<A-k>", "<cmd>resize +2<CR>", "Taller window" },

  { "<leader>wv", "<C-w>v", "[W]indow [V]ertical split" },
  { "<leader>ws", "<C-w>s", "[W]indow [S]plit horizontally" },
  { "<leader>wd", "<C-w>c", "[W]indow [D]elete" },
  { "<leader>wo", "<C-w>o", "[W]indow [O]nly (close others)" },
  { "<leader>w=", "<C-w>=", "[W]indow [=] equal sizes" },

  { "<leader>bn", "<cmd>bnext<CR>", "[B]uffer [N]ext" },
  { "<leader>bp", "<cmd>bprevious<CR>", "[B]uffer [P]revious" },
  { "<leader>bd", "<cmd>bdelete<CR>", "[B]uffer [D]elete" },

  -- Bracket motions, like ]h/[h for git hunks.
  { "]t", "<cmd>tabnext<CR>", "Next tab" },
  { "[t", "<cmd>tabprevious<CR>", "Previous tab" },
})

------------------------------------------------------------------------
-- Search (fzf-lua)
------------------------------------------------------------------------

local function search_in_buffer()
  fzf.blines({ winopts = { preview = { hidden = true } } })
end

local function search_open_files()
  fzf.live_grep({ grep_open_files = true, prompt = "Open Files❯ " })
end

local function search_config()
  fzf.files({ cwd = vim.fn.stdpath("config") })
end

groups({ { "<leader>s", group = "[S]earch" } })

bind({
  { "\\", fzf.files, "Files" },
  { "<leader><leader>", fzf.buffers, "Switch buffer" },
  { "<leader>/", search_in_buffer, "Search in buffer" },

  { "<leader>sf", fzf.files, "[S]earch [F]iles" },
  { "<leader>sg", fzf.live_grep, "[S]earch by [G]rep" },
  { "<leader>sw", fzf.grep_cword, "[S]earch current [W]ord" },
  { "<leader>sb", fzf.buffers, "[S]earch [B]uffers" },
  { "<leader>so", fzf.oldfiles, "[S]earch [O]ld files" },
  { "<leader>sh", fzf.help_tags, "[S]earch [H]elp" },
  { "<leader>sk", fzf.keymaps, "[S]earch [K]eymaps" },
  { "<leader>sd", fzf.diagnostics_workspace, "[S]earch [D]iagnostics" },
  { "<leader>sc", fzf.commands, "[S]earch [C]ommands" },
  { "<leader>sm", fzf.marks, "[S]earch [M]arks" },
  { "<leader>sr", fzf.resume, "[S]earch [R]esume" },
  { "<leader>ss", fzf.builtin, "[S]earch [S]ources" },
  { "<leader>sS", fzf.lsp_live_workspace_symbols, "[S]earch workspace [S]ymbols" },
  { "<leader>s/", search_open_files, "[S]earch [/] in open files" },
  { "<leader>sn", search_config, "[S]earch [N]eovim config" },
})

------------------------------------------------------------------------
-- Format, UI toggles
------------------------------------------------------------------------

local function toggle_background()
  vim.o.background = vim.o.background == "dark" and "light" or "dark"
  print("Switched to " .. vim.o.background .. " mode")
end

groups({
  { "<leader>f", group = "[F]ormat", mode = { "n", "x" } },
  { "<leader>ft", group = "[F]ormat [T]oggle" },
  { "<leader>u", group = "[U]I / Toggle" },
})

bind({
  { "<leader>fb", format.format_buffer, "[F]ormat [B]uffer", mode = { "n", "x" } },
  { "<leader>ftt", format.format_toggle_trim, "[F]ormat [T]oggle [T]rim" },
  { "<leader>ut", toggle_background, "[U]I [T]heme light/dark" },
  { "<leader>ud", diagnostics.cycle_style, "[U]I [D]iagnostics style" },
  { "<leader>uz", diagnostics.toggle_zen_style, "[U]I [Z]en (hide diagnostics)" },
})

------------------------------------------------------------------------
-- LSP: buffer-local, applied by core/lsp.lua when a server attaches
------------------------------------------------------------------------

groups({
  { "<leader>c", group = "[C]ode", mode = { "n", "x" } },
  { "<leader>r", group = "[R]ename" },
  { "<leader>i", group = "[I]nspect (LSP)" },
})

function M.lsp(bufnr, client)
  local peek = require("goto-preview")

  bind({
    { "gd", fzf.lsp_definitions, "[G]oto [D]efinition" },
    { "gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration" },
    { "gr", fzf.lsp_references, "[G]oto [R]eferences" },
    { "gI", fzf.lsp_implementations, "[G]oto [I]mplementation" },
    { "<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame" },
    { "<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", mode = { "n", "x" } },

    -- Lowercase pops up a float and leaves the cursor in place, uppercase
    -- jumps. Peek floats are real windows: edit, gd, or :q them.
    { "<leader>ih", vim.lsp.buf.hover, "[I]nspect [H]over docs" },
    { "<leader>is", vim.lsp.buf.signature_help, "[I]nspect [S]ignature" },
    { "<leader>ie", vim.diagnostic.open_float, "[I]nspect [E]rror under cursor" },
    { "<leader>id", peek.goto_preview_definition, "[I]nspect [D]efinition" },
    { "<leader>it", peek.goto_preview_type_definition, "[I]nspect [T]ype definition" },
    { "<leader>iT", fzf.lsp_typedefs, "[I]nspect [T]ype definition (jump)" },
    { "<leader>ii", peek.goto_preview_implementation, "[I]nspect [I]mplementation" },
    { "<leader>iq", peek.close_all_win, "[I]nspect: [Q]uit peek windows" },
  }, { buffer = bufnr })

  if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
    local function toggle_inlay_hints()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
    end

    bind({ { "<leader>ui", toggle_inlay_hints, "[U]I [I]nlay hints" } }, { buffer = bufnr })
  end
end

------------------------------------------------------------------------
-- Git: fzf pickers everywhere, hunk actions where gitsigns attaches
------------------------------------------------------------------------

groups({ { "<leader>g", group = "[G]it" } })

bind({
  { "<leader>gf", fzf.git_files, "[G]it [F]iles" },
  { "<leader>gs", fzf.git_status, "[G]it [S]tatus" },
  { "<leader>gc", fzf.git_commits, "[G]it [C]ommits" },
  { "<leader>gb", fzf.git_branches, "[G]it [B]ranches" },
  { "<leader>gl", fzf.git_bcommits, "[G]it file [L]og" },
})

-- Called from gitsigns' on_attach (coding/plugins/gitsigns.lua).
function M.gitsigns(bufnr)
  local gs = require("gitsigns")
  local git = require("config.git")

  groups({
    { "<leader>gh", group = "[G]it [H]unk", mode = { "n", "v" }, buffer = bufnr },
    { "<leader>ug", group = "[U]I [G]it", buffer = bufnr },
  })

  bind({
    { "]h", git.next_hunk, "Next git hunk" },
    { "[h", git.prev_hunk, "Previous git hunk" },

    -- Toggles: on an already-staged hunk it unstages.
    { "<leader>ghs", gs.stage_hunk, "[G]it [H]unk [S]tage / unstage" },
    { "<leader>ghs", git.stage_selection, "[G]it [H]unk [S]tage / unstage selection", mode = "v" },
    { "<leader>ghS", git.stage_buffer, "[G]it [H]unk: [S]tage whole file" },
    { "<leader>ghr", git.reset_hunk, "[G]it [H]unk [R]eset" },
    { "<leader>ghr", git.reset_selection, "[G]it [H]unk [R]eset selection", mode = "v" },
    { "<leader>ghR", git.reset_buffer, "[G]it [H]unk: [R]eset whole file" },
    { "<leader>ghp", gs.preview_hunk_inline, "[G]it [H]unk [P]review" },
    { "<leader>ghb", gs.blame_line, "[G]it [H]unk: [B]lame line" },
    { "<leader>ghB", git.blame_full, "[G]it [H]unk: full [B]lame" },
    { "<leader>ghd", gs.diffthis, "[G]it [H]unk: [D]iff against index" },
    { "<leader>ghD", git.diff_head, "[G]it [H]unk: [D]iff against HEAD" },

    { "<leader>ugb", gs.toggle_current_line_blame, "[U]I [G]it [B]lame" },
    { "<leader>ugw", gs.toggle_word_diff, "[U]I [G]it [W]ord diff" },

    { "ih", ":<C-U>Gitsigns select_hunk<CR>", "Inner git hunk", mode = { "o", "x" } },
  }, { buffer = bufnr, silent = true })
end

------------------------------------------------------------------------
-- Coding profile only
------------------------------------------------------------------------

local dap = optional("dap")
if dap then
  local debug = require("config.debug")
  local breakpoints = require("persistent-breakpoints.api")
  local dapui = require("dapui")

  groups({ { "<leader>d", group = "[D]ebug" } })

  bind({
    -- F5 starts, the arrows step.
    { "<F5>", debug.continue, "Debug: continue" },
    { "<Up>", dap.step_back, "Debug: step back" },
    { "<Down>", dap.step_over, "Debug: step over" },
    { "<Right>", dap.step_into, "Debug: step into" },
    { "<Left>", dap.step_out, "Debug: step out" },

    { "<leader>db", breakpoints.toggle_breakpoint, "[D]ebug [B]reakpoint" },
    { "<leader>dB", breakpoints.set_conditional_breakpoint, "[D]ebug conditional [B]reakpoint" },
    { "<leader>dr", dap.restart, "[D]ebug [R]estart" },
    { "<leader>dp", dap.pause, "[D]ebug [P]ause" },
    { "<leader>dq", dap.terminate, "[D]ebug [Q]uit" },
    { "<leader>du", dapui.toggle, "[D]ebug [U]I" },
    { "<leader>de", debug.select_executable, "[D]ebug [E]xecutable" },
    { "<leader>dt", debug.select_target, "[D]ebug [T]arget" },
  })
end

local build = optional("config.build")
if build then
  local run = function(step)
    return function()
      build.run(step)
    end
  end

  groups({ { "<leader>m", group = "[M]ake" } })

  bind({
    { "<leader>mb", run("build"), "[M]ake [B]uild" },
    { "<leader>mf", run("flash"), "[M]ake [F]lash" },
    { "<leader>mc", run("clean"), "[M]ake [C]lean" },
    { "<leader>mt", build.select_profile, "[M]ake [T]arget profile" },
  })
end

-- neotest fills in .run/.summary/.output during setup, so look them up on
-- keypress rather than here.
local neotest = optional("neotest")
if neotest then
  local function test_nearest()
    neotest.run.run()
  end

  local function test_file()
    neotest.run.run(vim.fn.expand("%"))
  end

  local function test_summary()
    neotest.summary.toggle()
  end

  local function test_output()
    neotest.output.open({ enter = true })
  end

  groups({ { "<leader>t", group = "[T]est" } })

  bind({
    { "<leader>tr", test_nearest, "[T]est [R]un nearest" },
    { "<leader>tf", test_file, "[T]est [F]ile" },
    { "<leader>ts", test_summary, "[T]est [S]ummary" },
    { "<leader>to", test_output, "[T]est [O]utput" },
  })
end

if optional("trouble") then
  groups({ { "<leader>x", group = "Trouble" } })

  bind({
    { "<leader>xx", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Trouble: buffer diagnostics" },
    { "<leader>xX", "<cmd>Trouble diagnostics toggle<CR>", "Trouble: all diagnostics" },
    { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", "Trouble: symbols" },
    { "<leader>xl", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", "Trouble: LSP references" },
    { "<leader>xL", "<cmd>Trouble loclist toggle<CR>", "Trouble: location list" },
    { "<leader>xQ", "<cmd>Trouble qflist toggle<CR>", "Trouble: quickfix list" },
  })
end

if optional("neo-tree") then
  -- The same key closes it again from inside (coding/plugins/neo-tree.lua).
  bind({ { "<leader>\\", "<cmd>Neotree toggle<CR>", "File tree", silent = true } })
end

------------------------------------------------------------------------
-- Writing profile only
------------------------------------------------------------------------

local preview = optional("writing.preview")
if preview then
  bind({ { "<leader>p", preview.toggle, "Typst [P]review" } })
end

return M
