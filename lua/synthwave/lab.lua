-- :SynthLab: edit the synthwave palette live. Left: palette + HSL picker. Right: real windows,
-- floats and highlight groups (code, tree, diff, markdown, telescope, harpoon, pmenu, statuslines).
local M = {}
local api = vim.api
local ns = api.nvim_create_namespace("synthlab")
local BAR = 32 -- picker bar width in cells
local BAR_COL = 3 -- bar cells start after " H "

local S = {} -- state: path, names, pal, hsl, sel, buf, win, first (first list row), bars

-- color math ---------------------------------------------------------------

local function round(x) return math.floor(x + 0.5) end

local function hex2hsl(hex)
  local r, g, b = tonumber(hex:sub(2, 3), 16) / 255, tonumber(hex:sub(4, 5), 16) / 255, tonumber(hex:sub(6, 7), 16) / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l = (max + min) / 2
  if max == min then return { 0, 0, l } end
  local d = max - min
  local s = l > 0.5 and d / (2 - max - min) or d / (max + min)
  local h
  if max == r then
    h = (g - b) / d + (g < b and 6 or 0)
  elseif max == g then
    h = (b - r) / d + 2
  else
    h = (r - g) / d + 4
  end
  return { h * 60, s, l }
end

local function hsl2hex(h, s, l)
  local a = s * math.min(l, 1 - l)
  local function f(n)
    local k = (n + h / 30) % 12
    return round((l - a * math.max(-1, math.min(k - 3, 9 - k, 1))) * 255)
  end
  return string.format("#%02x%02x%02x", f(0), f(8), f(4))
end

for _, hex in ipairs({ "#ff3366", "#0a0a0a", "#47ffa0", "#ffffff", "#000000", "#40c4ff" }) do
  assert(hsl2hex(unpack(hex2hsl(hex))) == hex, "hsl round trip failed for " .. hex)
end

-- palette file -------------------------------------------------------------

local function read_palette()
  S.names, S.pal, S.hsl = {}, {}, {}
  for _, line in ipairs(vim.fn.readfile(S.path)) do
    local name, hex = line:match('^%s*([%w_]+)%s*=%s*"(#%x%x%x%x%x%x)"')
    if name then
      table.insert(S.names, name)
      S.pal[name] = hex:lower()
    end
  end
end

-- Rewrite only the hex values, so comments and order stay as written.
local function save_palette()
  local text = table.concat(vim.fn.readfile(S.path), "\n")
  for name, hex in pairs(S.pal) do
    text = text:gsub('(\n%s*' .. name .. '%s*=%s*")#%x+', "%1" .. hex)
  end
  vim.fn.writefile(vim.split(text, "\n"), S.path)
  vim.notify("SynthLab: saved " .. S.path)
end

-- left panel ----------------------------------------------------------------

local function hsl_of(name)
  S.hsl[name] = S.hsl[name] or hex2hsl(S.pal[name])
  return S.hsl[name]
end

local function render()
  local name = S.names[S.sel]
  local hsl = hsl_of(name)
  local lines = { " SYNTHLAB  " .. vim.fn.fnamemodify(S.path, ":~"), "", "        " .. name .. "  " .. S.pal[name], "" }
  S.bars = {}
  for axis, label in ipairs({ "H", "S", "L" }) do
    table.insert(lines, " " .. label .. " " .. string.rep(" ", BAR))
    S.bars[#lines] = axis
    local pos = round(hsl[axis] / (axis == 1 and 360 or 1) * (BAR - 1))
    table.insert(lines, string.rep(" ", BAR_COL + pos) .. "▲")
  end
  vim.list_extend(lines, {
    "",
    " h/l hue   [/] sat   -/= light",
    " <CR> hex   w save   r revert   q quit",
    " click or drag on a bar to pick",
    "",
  })
  S.first = #lines + 1
  for _, n in ipairs(S.names) do
    table.insert(lines, string.format("  %s  %-12s %s", "    ", n, S.pal[n]))
  end

  vim.bo[S.buf].modifiable = true
  api.nvim_buf_set_lines(S.buf, 0, -1, false, lines)
  vim.bo[S.buf].modifiable = false
  api.nvim_buf_clear_namespace(S.buf, ns, 0, -1)

  local function hl(row, s, e, group) api.nvim_buf_set_extmark(S.buf, ns, row - 1, s, { end_col = e, hl_group = group }) end
  hl(1, 0, 9, "Title")
  api.nvim_set_hl(0, "SynthLabSel", { bg = S.pal[name] })
  hl(3, 1, 7, "SynthLabSel")
  hl(3, 8, 8 + #name, "Title")
  for row, axis in pairs(S.bars) do
    for i = 0, BAR - 1 do
      local t = i / (BAR - 1)
      local h, s, l = unpack(hsl)
      if axis == 1 then h = t * 360 elseif axis == 2 then s = t else l = t end
      local group = ("SynthLabBar%d_%d"):format(axis, i)
      api.nvim_set_hl(0, group, { bg = hsl2hex(h, s, l) })
      hl(row, BAR_COL + i, BAR_COL + i + 1, group)
    end
  end
  for i, n in ipairs(S.names) do
    api.nvim_set_hl(0, "SynthLab_" .. n, { bg = S.pal[n] })
    hl(S.first + i - 1, 2, 6, "SynthLab_" .. n)
    if i == S.sel then hl(S.first + i - 1, 8, 8 + #n, "Title") end
  end
end

local function apply()
  require("synthwave").load(S.pal)
  render()
end

local function set_hsl(axis, value)
  local name = S.names[S.sel]
  local hsl = hsl_of(name)
  hsl[axis] = axis == 1 and value % 360 or math.max(0, math.min(1, value))
  S.pal[name] = hsl2hex(unpack(hsl))
  apply()
end

local function nudge(axis, delta)
  return function() set_hsl(axis, hsl_of(S.names[S.sel])[axis] + delta) end
end

local function click()
  local m = vim.fn.getmousepos()
  if m.winid ~= S.win then return end
  local axis = S.bars[m.line]
  if axis then
    local t = math.max(0, math.min(1, (m.column - 1 - BAR_COL) / (BAR - 1)))
    set_hsl(axis, axis == 1 and t * 359.9 or t)
  elseif m.line >= S.first then
    api.nvim_win_set_cursor(S.win, { m.line, 0 })
  end
end

-- right side: real windows --------------------------------------------------

local function scratch(lines, ft)
  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  if ft then vim.bo[buf].filetype = ft end
  vim.keymap.set("n", "q", "<cmd>tabclose<cr>", { buffer = buf, nowait = true })
  return buf
end

-- Highlight every plain-text match of `pat` (or only match number `nth`).
local function mark(buf, pat, group, nth, opts)
  assert(pat ~= "", "mark: empty pattern")
  local count = 0
  for row, line in ipairs(api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local init = 1
    while true do
      local s, e = line:find(pat, init, true)
      if not s then break end
      count = count + 1
      if not nth or nth == count then
        api.nvim_buf_set_extmark(buf, ns, row - 1, s - 1,
          vim.tbl_extend("force", { end_col = e, hl_group = group, priority = 200 }, opts or {}))
      end
      init = e + 1
    end
  end
end

local function row_of(buf, pat)
  for row, line in ipairs(api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if line:find(pat, 1, true) then return row - 1 end
  end
end

local function float(buf, cfg, winhl)
  local win = api.nvim_open_win(buf, false, vim.tbl_extend("force",
    { relative = "editor", style = "minimal", focusable = false, zindex = 50 }, cfg))
  vim.wo[win].winhighlight = winhl or ""
  return win
end

local code = {
  "-- synthwave preview: every color here is a real highlight group",
  "local M = { cache = {}, enabled = true, retries = 3, ratio = 0.5 }",
  'local harpoon = require("harpoon")',
  "",
  "---@param items string[]",
  "function M.render(items, opts)",
  "  local width = opts.width or 80 -- TODO: read it from the window",
  "  local ok, err = pcall(vim.api.nvim_buf_set_lines, 0, 0, -1, false, items)",
  "  if not ok then",
  '    vim.notify("render failed: " .. err, vim.log.levels.ERROR)',
  "    return nil",
  "  end",
  "  for i, item in ipairs(items) do",
  '    local line = string.format("%3d\\t%s\\n", i, item:upper())',
  "    M.cache[item] = { width = width * M.ratio, done = true }",
  "  end",
  "  return #items > 0 and self or false",
  "end",
  "",
  'local pattern = "^%s*(%w+)$"',
  "return M",
}

local function open_code(win)
  local buf = scratch(code, "lua")
  api.nvim_win_set_buf(win, buf)
  vim.wo[win].signcolumn = "yes:2"
  local r = function(p) return row_of(buf, p) end
  local sign = function(row, text, group) api.nvim_buf_set_extmark(buf, ns, row, 0, { sign_text = text, sign_hl_group = group }) end
  sign(r("local width"), "┃", "GitSignsChange")
  sign(r("local ok"), "┃", "GitSignsAdd")
  sign(r("if not ok"), "┃", "GitSignsAdd")
  sign(r("for i, item"), "▁", "GitSignsDelete")
  vim.diagnostic.set(ns, buf, {
    { lnum = r("self or"), col = 26, end_col = 30, severity = 1, message = "undefined global 'self'" },
    { lnum = r("local line"), col = 10, end_col = 14, severity = 2, message = "unused local 'line'" },
    { lnum = r("local harpoon"), col = 6, end_col = 13, severity = 3, message = "harpoon is loaded lazily" },
    { lnum = r("local pattern"), col = 6, end_col = 13, severity = 4, message = "can be inlined" },
  }, { virtual_text = true, signs = true, underline = true })
  mark(buf, "items", "Search")
  mark(buf, "items", "CurSearch", 3)
  mark(buf, "vim.api.nvim_buf_set_lines", "Visual")
  mark(buf, "(", "MatchParen", 7)
  mark(buf, ")", "MatchParen", 7)
  api.nvim_buf_set_extmark(buf, ns, r("local width"), 13, { virt_text = { { ": integer", "LspInlayHint" } }, virt_text_pos = "inline" })
  for col, label in pairs({ [8] = "a", [24] = "s" }) do
    api.nvim_buf_set_extmark(buf, ns, r("M.cache[item]"), col, { virt_text = { { label, "FlashLabel" } }, virt_text_pos = "overlay" })
  end
  api.nvim_win_set_cursor(win, { r("for i, item") + 1, 4 })
  return buf
end

local function open_tree(win)
  local buf = scratch({
    " ~/.config/nvim",
    " ▾ colors",
    " │   synthwave.lua",
    " ▾ lua",
    " │ ▾ plugins",
    " │ │   harpoon.lua",
    " │ │   telescope.lua   M",
    " │ ▾ synthwave",
    " │     init.lua        A",
    " │     lab.lua         ?",
    " │     old.lua         D",
    "     init.lua          M",
    "     lazy-lock.json",
  })
  api.nvim_win_set_buf(win, buf)
  vim.wo[win].winhighlight = "Normal:NeoTreeNormal,NormalNC:NeoTreeNormalNC,CursorLine:NeoTreeCursorLine,"
    .. "WinSeparator:NeoTreeWinSeparator,EndOfBuffer:NeoTreeEndOfBuffer"
  vim.wo[win].number, vim.wo[win].relativenumber, vim.wo[win].signcolumn = false, false, "no"
  mark(buf, "~/.config/nvim", "NeoTreeRootName")
  mark(buf, "▾", "NeoTreeDirectoryIcon")
  mark(buf, "│", "NeoTreeIndentMarker")
  for _, d in ipairs({ "colors", "lua", "plugins", "synthwave" }) do mark(buf, "▾ " .. d, "NeoTreeDirectoryName") end
  for pat, group in pairs({ ["telescope.lua   M"] = "NeoTreeGitModified", ["init.lua        A"] = "NeoTreeGitAdded",
    ["lab.lua         ?"] = "NeoTreeGitUntracked", ["old.lua         D"] = "NeoTreeGitDeleted",
    ["init.lua          M"] = "NeoTreeGitModified", ["lazy-lock.json"] = "NeoTreeGitIgnored" }) do
    mark(buf, pat, group)
  end
  api.nvim_win_set_cursor(win, { 7, 0 })
end

local function open_diff(win)
  local buf = scratch({
    "@@ -6,7 +6,8 @@ function M.render(items, opts)",
    "   local width = opts.width or 80",
    "-  local ok = pcall(render, items)",
    "+  local ok, err = pcall(render, items)",
    "+  if not ok then",
    "   for i, item in ipairs(items) do",
    "-    M.cache[item] = true",
    "+    M.cache[item] = { width = width }",
  }, "diff")
  api.nvim_win_set_buf(win, buf)
  for row, group in pairs({ [2] = "DiffDelete", [3] = "DiffAdd", [4] = "DiffAdd", [6] = "DiffChange", [7] = "DiffChange" }) do
    api.nvim_buf_set_extmark(buf, ns, row, 0, { line_hl_group = group })
  end
  mark(buf, ", err", "DiffText")
  mark(buf, "{ width = width }", "DiffText")
end

local function open_markdown(win)
  api.nvim_win_set_buf(win, scratch({
    "# Heading 1",
    "## Heading 2",
    "### Heading 3",
    "- a list with **bold**, *italic* and `inline code`",
    "> a quote with a [link](https://example.com)",
  }, "markdown"))
  vim.wo[win].conceallevel = 2
end

local function open_floats(code_win)
  local pos = api.nvim_win_get_position(code_win)
  local W = api.nvim_win_get_width(code_win)
  local tw = math.max(44, W - 84) -- keep the code (about 80 columns) visible on wide screens
  local col = pos[2] + W - tw - 2
  local row = pos[1] + 1

  local results = scratch({
    "  colors/synthwave.lua",
    "  lua/synthwave/init.lua",
    "  lua/synthwave/lab.lua",
    "> lua/synthwave/palette.lua",
  })
  float(results, { row = row, col = col, width = tw, height = 4, border = "rounded", title = " Results " },
    "Normal:TelescopeNormal,FloatBorder:TelescopeBorder,FloatTitle:TelescopeResultsTitle")
  mark(results, "sy", "TelescopeMatching")
  api.nvim_buf_set_extmark(results, ns, 3, 0, { line_hl_group = "TelescopeSelection" })
  mark(results, "> ", "TelescopeSelectionCaret")

  local prompt = scratch({ "> sy" })
  float(prompt, { row = row + 6, col = col, width = tw, height = 1, border = "rounded", title = " Find Files " },
    "Normal:TelescopePromptNormal,FloatBorder:TelescopePromptBorder,FloatTitle:TelescopePromptTitle")
  mark(prompt, ">", "TelescopePromptPrefix")
  api.nvim_buf_set_extmark(prompt, ns, 0, 0, { virt_text = { { "4 / 41", "TelescopePromptCounter" } }, virt_text_pos = "right_align" })

  local preview = scratch(vim.list_slice(vim.fn.readfile(S.path), 1, 7), "lua")
  float(preview, { row = row + 9, col = col, width = tw, height = 7, border = "rounded", title = " Preview " },
    "Normal:TelescopeNormal,FloatBorder:TelescopeBorder,FloatTitle:TelescopePreviewTitle")
  api.nvim_buf_set_extmark(preview, ns, 4, 0, { line_hl_group = "TelescopePreviewLine" })

  local harpoon = scratch({ "lua/synthwave/init.lua", "lua/synthwave/palette.lua", "init.lua" })
  local hw = float(harpoon, { row = row + 18, col = col, width = math.min(tw, 46), height = 3, border = "single", title = "Harpoon" })
  vim.wo[hw].number = true

  local pmenu = scratch({ " format     Function  string", " find       Function  string", " gsub       Function  string", " gmatch     Function  string" })
  float(pmenu, { relative = "win", win = code_win, bufpos = { 13, 27 }, row = 1, col = 0, width = 28, height = 4, zindex = 60 },
    "Normal:Pmenu")
  api.nvim_buf_set_extmark(pmenu, ns, 0, 0, { line_hl_group = "PmenuSel" })
  mark(pmenu, "Function", "PmenuKind")
  mark(pmenu, "string", "PmenuExtra")
  mark(pmenu, " f", "PmenuMatchSel", 1)
  mark(pmenu, " f", "PmenuMatch", 2)
end

function M.open()
  S.path = api.nvim_get_runtime_file("lua/synthwave/palette.lua", false)[1]
  read_palette()
  S.sel = 1

  vim.cmd("tabnew")
  local code_win = api.nvim_get_current_win()
  vim.cmd("topleft 44vsplit")
  S.win = api.nvim_get_current_win()
  api.nvim_set_current_win(code_win)
  vim.cmd("leftabove 30vsplit")
  local tree_win = api.nvim_get_current_win()
  open_tree(tree_win)
  api.nvim_set_current_win(code_win)
  vim.cmd("belowright 9split")
  open_markdown(api.nvim_get_current_win())
  vim.cmd("belowright vsplit")
  open_diff(api.nvim_get_current_win())
  api.nvim_set_current_win(code_win)
  open_code(code_win)

  S.buf = scratch({})
  api.nvim_set_current_win(S.win)
  api.nvim_win_set_buf(S.win, S.buf)
  vim.wo[S.win].number, vim.wo[S.win].relativenumber, vim.wo[S.win].signcolumn = false, false, "no"
  vim.wo[S.win].wrap = false
  for win, width in pairs({ [S.win] = 44, [tree_win] = 30 }) do
    api.nvim_win_set_width(win, width)
    vim.wo[win].winfixwidth = true
  end
  apply()
  open_floats(code_win)
  api.nvim_win_set_cursor(S.win, { S.first, 0 })

  local map = function(lhs, fn) vim.keymap.set("n", lhs, fn, { buffer = S.buf, nowait = true }) end
  map("h", nudge(1, -4))
  map("l", nudge(1, 4))
  map("[", nudge(2, -0.03))
  map("]", nudge(2, 0.03))
  map("-", nudge(3, -0.02))
  map("=", nudge(3, 0.02))
  map("w", save_palette)
  map("r", function() read_palette() apply() end)
  map("<LeftMouse>", click)
  map("<LeftDrag>", click)
  map("<CR>", function()
    local name = S.names[S.sel]
    vim.ui.input({ prompt = name .. " hex: ", default = S.pal[name] }, function(hex)
      if not (hex and hex:match("^#%x%x%x%x%x%x$")) then return end
      S.pal[name], S.hsl[name] = hex:lower(), nil
      apply()
    end)
  end)
  api.nvim_create_autocmd("CursorMoved", {
    buffer = S.buf,
    callback = function()
      local row = api.nvim_win_get_cursor(S.win)[1]
      if row < S.first then return api.nvim_win_set_cursor(S.win, { S.first, 0 }) end
      local sel = math.min(row - S.first + 1, #S.names)
      if sel ~= S.sel then
        S.sel = sel
        render()
      end
    end,
  })
end

return M
