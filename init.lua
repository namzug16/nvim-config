vim.g.mapleader = " "

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")
vim.api.nvim_set_option("clipboard", "unnamed")

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Basic settings
vim.opt.number = true         -- Line numbers
vim.opt.relativenumber = true -- Relative line numbers
vim.opt.cursorline = true     -- Highlight current line
vim.o.signcolumn = "yes"
vim.opt.wrap = false          -- Don't wrap lines
vim.opt.scrolloff = 10        -- Keep 10 lines above/below cursor
vim.opt.sidescrolloff = 8     -- Keep 8 columns left/right of cursor

-- File handling
vim.opt.backup = false                            -- Don't create backup files
vim.opt.writebackup = false                       -- Don't create backup before writing
vim.opt.swapfile = false                          -- Don't create swap files
vim.opt.undofile = true                           -- Persistent undo
vim.opt.undodir = vim.fn.expand("~/.vim/undodir") -- Undo directory
vim.opt.updatetime = 300                          -- Faster completion
vim.opt.timeoutlen = 500                          -- Key timeout duration
vim.opt.ttimeoutlen = 0                           -- Key code timeout
vim.opt.autoread = true                           -- Auto reload files changed outside vim
vim.opt.autowrite = false                         -- Don't auto save

-- split generation
vim.keymap.set("n", "<leader>wsh", ":split<CR>", { silent = true })
vim.keymap.set("n", "<leader>wsv", ":vsplit<CR>", { silent = true })

-- split navigation
vim.keymap.set("n", "<leader>wh", "<C-w>h", { silent = true })
vim.keymap.set("n", "<leader>wl", "<C-w>l", { silent = true })
vim.keymap.set("n", "<leader>wj", "<C-w>j", { silent = true })
vim.keymap.set("n", "<leader>wk", "<C-w>k", { silent = true })
vim.keymap.set("n", "<leader>wc", ":q<CR>", { silent = true })

-- insert mode navigation
vim.keymap.set("i", "<C-h>", "<left>")
vim.keymap.set("i", "<C-l>", "<right>")
vim.keymap.set("i", "<C-j>", "<down>")
vim.keymap.set("i", "<C-k>", "<up>")

-- buffers
vim.keymap.set("n", "<leader>bc", ":bp<bar>sp<bar>bn<bar>bd<CR>", { silent = true })
vim.keymap.set("n", "<leader>bl", ":bnext<CR>", { silent = true })
vim.keymap.set("n", "<leader>bh", ":bprev<CR>", { silent = true })

-- save all files
vim.keymap.set("n", "<leader>wa", ":wa<CR>", { silent = true })

-- extra
vim.keymap.set({ "n", "v" }, "1k", "<C-U>zz", { silent = true })
vim.keymap.set({ "n", "v" }, "1j", "<C-D>zz", { silent = true })

-- search
vim.opt.ignorecase = true
vim.opt.smartcase = false

-- Copy Full File-Path
vim.keymap.set("n", "<leader>pa", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  print("file:", path)
end)

-- folding
vim.opt.foldmethod = "marker"

-- Better indenting in visual mode
vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Better J behavior
vim.keymap.set("n", "J", "m'J`'", { desc = "Join lines and keep cursor" })

-- Center screen when jumping
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- Move lines up/down
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- colors
local themes = {
  green = { fg = "#00FF00", bg = "#000000" },
  basic = {}, -- plain synthwave, no overrides
}

local theme_file = vim.fn.stdpath("state") .. "/theme"

local function set_theme(name)
  local t = themes[name]
  if not t then
    return vim.notify("unknown theme: " .. name, vim.log.levels.ERROR)
  end
  vim.cmd.colorscheme("synthwave")

  if t.fg then
    local function hl(group, opts) vim.api.nvim_set_hl(0, group, opts) end
    for _, group in ipairs({
      "MiniIndentscopeSymbol", "WinSeparator", "LineNr", "TelescopeBorder", "TelescopePromptCounter",
      "TelescopePromptPrefix", "TelescopePromptTitle", "TelescopeResultsTitle", "TelescopePreviewTitle",
      "TelescopeSelectionCaret",
    }) do
      hl(group, { fg = t.fg, bg = "NONE" })
    end
    hl("DashboardHeader", { fg = t.fg, bold = true })
    hl("StatusLine", { fg = t.bg, bg = t.fg })
    hl("StatusLineNC", { fg = t.fg, bg = t.bg })
    hl("StatusLineBold", { bold = true })
  end
  return true
end

-- :Theme basic (saved for next start), or one-off from the shell: NVIM_THEME=basic nvim
vim.api.nvim_create_user_command("Theme", function(opts)
  if set_theme(opts.args) then vim.fn.writefile({ opts.args }, theme_file) end
end, {
  nargs = 1,
  complete = function() return vim.tbl_keys(themes) end,
})
vim.api.nvim_create_user_command("SynthLab", function() require("synthwave.lab").open() end, {})
local saved = vim.fn.filereadable(theme_file) == 1 and vim.fn.readfile(theme_file)[1]
set_theme(vim.env.NVIM_THEME or (themes[saved] and saved) or "green")

-- Replace Search Command
vim.api.nvim_create_user_command('RS', function(opts)
  local search = vim.fn.getreg('/')
  local replacement = opts.args
  vim.cmd('%s/\\V' .. search .. '/' .. replacement .. '/g')
end, { nargs = 1 })

-- ============================================================================
-- STATUSLINE
-- ============================================================================

-- Git branch function
local function git_branch()
  local head = vim.b.gitsigns_head
  if head and head ~= "" then
    return "  " .. head .. " "
  end
  return ""
end

-- File status
local function file_editing_status()
  local modified = vim.bo.modified
  local readonly = vim.bo.readonly
  local res = ""

  if modified then
    res = "*"
  elseif readonly then
    res = "-RO"
  end

  return res
end

-- Mode indicators with icons
local function mode_icon()
  local mode = vim.fn.mode()
  local modes = {
    n = "++NORMAL++",
    i = "++INSERT++",
    v = "++VISUAL++",
    V = "++V-LINE++",
    ["\22"] = "V-BLOCK", -- Ctrl-V
    c = "++COMMAND++",
    s = "SELECT",
    S = "S-LINE",
    ["\19"] = "S-BLOCK", -- Ctrl-S
    R = "REPLACE",
    r = "REPLACE",
    ["!"] = "SHELL",
    t = "++TERMINAL++"
  }
  return modes[mode] or ("  " .. mode:upper())
end

_G.mode_icon = mode_icon
_G.git_branch = git_branch
_G.file_editing_status = file_editing_status

-- Function to change statusline based on window focus
local function setup_dynamic_statusline()
  vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
    callback = function()
      -- Neovim 0.12 draws statuslines in floats (e.g. Telescope) when one is set
      if vim.api.nvim_win_get_config(0).relative ~= "" then return end
      vim.opt_local.statusline = table.concat {
        "  ",
        "%#StatusLineBold#",
        "%{v:lua.mode_icon()}",
        "%#StatusLine#",
        " [%t]",
        "%{v:lua.file_editing_status()}",
        "%=",
        "%{v:lua.git_branch()}",
        " - ",
        "%l:%c",
        "  ",
      }
    end
  })

  vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
    callback = function()
      if vim.api.nvim_win_get_config(0).relative ~= "" then return end
      vim.opt_local.statusline = "  [%t]%{v:lua.file_editing_status()}%=%l:%c  "
    end
  })
end

setup_dynamic_statusline()
