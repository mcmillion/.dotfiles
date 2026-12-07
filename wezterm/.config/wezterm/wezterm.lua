-- WezTerm config: dedicated herdr window for the second monitor
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- Open straight into herdr (it reattaches to the running session if one exists)
config.default_prog = { 'herdr' }

-- Plain PowerShell is still available: right-click the + tab button, or Ctrl+Shift+Space
config.launch_menu = {
  { label = 'herdr', args = { 'herdr' } },
  { label = 'PowerShell', args = { 'powershell.exe', '-NoLogo' } },
}

-- Look & feel
-- One Dark with a darkened background, matching ghostty in mcmillion/.dotfiles
config.colors = {
  foreground = '#abb2bf',
  background = '#1c1f24',
  cursor_bg = '#e06c75',
  cursor_fg = '#000000',
  cursor_border = '#e06c75',
  selection_fg = '#282c34',
  selection_bg = '#979eab',
  split = '#3e4452',
  ansi = { '#2c323c', '#e06c75', '#98c379', '#e5c07b', '#61afef', '#c678dd', '#56b6c2', '#979eab' },
  brights = { '#3e4452', '#e06c75', '#98c379', '#e5c07b', '#61afef', '#c678dd', '#56b6c2', '#abb2bf' },
  tab_bar = {
    background = '#1c1f24',
    active_tab = { bg_color = '#2c323c', fg_color = '#abb2bf' },
    inactive_tab = { bg_color = '#1c1f24', fg_color = '#5c6370' },
    inactive_tab_hover = { bg_color = '#2c323c', fg_color = '#abb2bf' },
    new_tab = { bg_color = '#1c1f24', fg_color = '#5c6370' },
    new_tab_hover = { bg_color = '#2c323c', fg_color = '#abb2bf' },
  },
}
-- Per-user installed fonts (Iosevka lives here)
config.font_dirs = { wezterm.home_dir .. '/AppData/Local/Microsoft/Windows/Fonts' }
-- Iosevka Term (not plain Iosevka): strictly single-width glyphs, so nothing
-- spills into the neighbouring cell. Ligatures off, matching ghostty.
config.font = wezterm.font_with_fallback {
  'Iosevka Term',
  'JetBrains Mono',                           -- bundled fallback
}
config.harfbuzz_features = { 'liga=0', 'calt=0', 'dlig=0' }
config.font_size = 12                         -- Iosevka is narrow; bump a point
-- Thin one-line tab strip doubles as the title bar: drag its empty area to move,
-- double-click to maximize; min/max/close buttons sit on the right.
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.integrated_title_button_style = 'Windows'
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.window_padding = { left = 6, right = 6, top = 4, bottom = 4 }
config.initial_cols = 160
config.initial_rows = 48

-- Quiet & light while gaming
config.audible_bell = 'Disabled'
config.max_fps = 60
config.animation_fps = 1
-- Blinking cursor (focused window only; unfocused shows a static hollow one).
-- Constant easing = hard on/off, so it needs no animation frames and stays
-- cheap with animation_fps = 1.
config.default_cursor_style = 'BlinkingBlock'
config.cursor_blink_rate = 500
config.cursor_blink_ease_in = 'Constant'
config.cursor_blink_ease_out = 'Constant'

-- Closing the window just detaches herdr; agents keep running, so don't nag
config.window_close_confirmation = 'NeverPrompt'

-- Move the chrome-less window: Ctrl+Shift + left-drag anywhere in it.
-- Second entry makes it work while herdr has captured the mouse.
local drag = { Drag = { streak = 1, button = 'Left' } }
config.mouse_bindings = {
  { event = drag, mods = 'CTRL|SHIFT', action = wezterm.action.StartWindowDrag },
  { event = drag, mods = 'CTRL|SHIFT', action = wezterm.action.StartWindowDrag, mouse_reporting = true },
}

config.keys = {
  { key = 'Space', mods = 'CTRL|SHIFT', action = wezterm.action.ShowLauncher },
}

return config
