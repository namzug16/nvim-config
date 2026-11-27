# Neovim config

## Themes

The colorscheme is **synthwave**. It is a port of
[Dark SynthWave '84](https://github.com/brainomite/dark-synthwave-vscode).

There are two themes:

| Theme   | What it shows                                       |
| ------- | --------------------------------------------------- |
| `green` | synthwave with the green line numbers, borders and statusline |
| `basic` | synthwave only, with no changes                     |

### Change the theme

In Neovim:

```vim
:Theme basic
:Theme green
```

Press `Tab` after `:Theme ` to see the theme names.

Neovim saves your choice in `~/.local/state/nvim/theme` and loads it at the
next start. If there is no saved theme, Neovim uses `green`.

From the terminal, for one session only (the saved theme does not change):

```sh
NVIM_THEME=basic nvim
```

## SynthLab: edit the colors live

SynthLab is a color editor that runs inside Neovim.

### Start it

From the terminal:

```sh
nvim +SynthLab
```

Or in Neovim:

```vim
:SynthLab
```

SynthLab opens in a new tab. Use a terminal that is about 200 columns wide.
If the terminal is smaller, the floating windows cover the code.

### What you see

- **Left side:** the palette (all colors), and a picker with hue (H),
  saturation (S) and lightness (L) bars for the selected color.
- **Right side:** examples that use the real highlight groups. When you change
  a color, the examples change immediately:
  - code with line numbers, git signs, diagnostics, search matches, selection,
    an inlay hint, flash labels and a completion menu
  - a file tree with git status colors
  - Telescope (results, prompt, preview) and the Harpoon menu
  - Markdown headings and a diff
  - active and inactive statuslines

The tree, Telescope, Harpoon and completion menu are copies of the plugins.
They use the real colors, but you cannot use them.

### Keys

Use these keys in the palette window (left side):

| Key        | Action                              |
| ---------- | ----------------------------------- |
| `j` / `k`  | Select the next or previous color   |
| `h` / `l`  | Decrease or increase the hue        |
| `[` / `]`  | Decrease or increase the saturation |
| `-` / `=`  | Decrease or increase the lightness  |
| `Enter`    | Type a hex value, for example `#ff3366` |
| click, drag | Set the value on an H, S or L bar  |
| `w`        | Save the colors to the palette file |
| `r`        | Revert to the saved palette file    |
| `q`        | Close SynthLab                      |

### Save your changes

Press `w` to save. SynthLab writes the new hex values to
`lua/synthwave/palette.lua`. Your comments and the order of the colors do not
change.

If you close SynthLab without saving, the changed colors stay on screen. To
remove them, run `:Theme basic` (or `:Theme green`), or restart Neovim.

SynthLab always shows plain synthwave, also when you use the `green` theme.

## Files

| File                          | Contents                                  |
| ----------------------------- | ----------------------------------------- |
| `lua/synthwave/palette.lua`   | The colors. Edit them here or with SynthLab |
| `lua/synthwave/init.lua`      | The highlight groups made from the colors |
| `colors/synthwave.lua`        | Loads the scheme for `:colorscheme synthwave` |
| `lua/synthwave/lab.lua`       | SynthLab                                  |
