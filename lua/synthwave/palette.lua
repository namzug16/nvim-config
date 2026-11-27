-- Dark SynthWave '84 (brainomite/dark-synthwave-vscode), ported to Neovim.
-- VS Code alpha colors are pre-blended on `bg`. :SynthLab edits the hex values in this file.
return {
  -- surfaces
  bg = "#0a0a0a",        -- editor.background
  bg_dark = "#000000",   -- sideBar / statusBar / tabs
  bg_hl = "#191919",     -- editor.lineHighlightBackground #ffffff10
  bg_float = "#1e1e1e",  -- editorWidget / suggest / hover
  bg_sel = "#2c313a",    -- editorSuggestWidget.selectedBackground
  visual = "#0c1a8a",    -- editor.selectionBackground #0026ff69
  search = "#20546c",    -- editor.findMatchBackground #40c3ff66
  search_alt = "#2b2b2b", -- editor.findMatchHighlightBackground #ffffff22
  diff_add = "#082227",  -- diffEditor.insertedTextBackground #00809B33
  diff_del = "#2a0f14",
  diff_chg = "#0d1f2d",
  diff_txt = "#173a52",

  -- text
  fg = "#f8f8f0",        -- editor.foreground
  fg_dim = "#9d9d9d",    -- sideBar.foreground #ffffff99
  comment = "#848bbd",   -- comment
  line_nr = "#3b3b3b",   -- editorLineNumber.foreground #ffffff33
  indent = "#2b2b2b",    -- editorIndentGuide.background #ffffff22
  border = "#292929",    -- sideBar.border #ffffff20
  punct = "#b6b1b1",     -- key-value separator / template punctuation

  -- neon
  pink = "#ff3366",      -- focusBorder / activityBar.activeBorder #f36
  yellow = "#fede5d",    -- keyword / storage / operator
  orange = "#ff8b39",    -- string
  coral = "#f97e72",     -- constant / regex / unit
  red = "#fe4450",       -- entity / class / support
  var = "#f73232",       -- variable
  rust = "#dd5500",      -- inherited class / link
  cyan = "#36f9f6",      -- function / escape
  sky = "#2ee2fa",       -- numbers / object path
  mint = "#72f1b8",      -- tag / import / export
  teal = "#28b881",      -- parameter
  lime = "#1afc65",      -- language constant (true, null)
  magenta = "#ff7edb",   -- property / heading
  hotpink = "#f735c0",   -- support variable
  blue = "#40c4ff",      -- badge / links / modified
  green = "#47ffa0",     -- button / added
  error = "#ff5252",
  warning = "#ffab40",
}
