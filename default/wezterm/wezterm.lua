-- Pull in the wezterm API
local wezterm = require 'wezterm'

local act = wezterm.action
-- This will hold the configuration.
local config = wezterm.config_builder()

local function is_herdr(pane)
  local process = pane:get_foreground_process_name()
  return process == 'herdr' or (process and process:match '/herdr$')
end

local function herdr_or_wezterm(key, wezterm_action, mods)
  mods = mods or 'ALT'
  return wezterm.action_callback(function(window, pane)
    if is_herdr(pane) then
      window:perform_action(act.SendKey { key = key, mods = mods }, pane)
    else
      window:perform_action(wezterm_action, pane)
    end
  end)
end

-- This is where you actually apply your config choices

config.initial_cols = 120
config.initial_rows = 53
config.window_padding = {
  left = '1cell',
  right = '1cell',
  top = '0.5cell',
  bottom = '0.6cell',
}

config.default_prog = { 'nu' }
config.color_scheme = 'Tokyo Night'

config.font = wezterm.font 'JetBrains Mono'
config.font_size = 10.0

config.use_fancy_tab_bar = false
config.window_close_confirmation = "NeverPrompt"

config.mouse_bindings = {
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelection 'Clipboard',
  },
}

-- get default key tables
local key_tables = wezterm.gui.default_key_tables()

-- override only "y" in copy_mode
table.insert(key_tables.copy_mode, {
  key = "y",
  mods = "NONE",
  action = act.Multiple { act.CopyTo 'Clipboard', act.CopyMode 'Close' },
})
table.insert(key_tables.copy_mode, {
  key = "Enter",
  mods = "NONE",
  action = act.Multiple { act.CopyTo 'Clipboard', act.CopyMode 'Close' },
})

config.key_tables = key_tables

config.key_tables.alt_p_prefix = {
  { key = 'e',          action = act.SplitHorizontal {} },
  { key = 'i',          action = act.SplitVertical {} },
  { key = 'x',          action = act.CloseCurrentPane { confirm = false } },
  { key = 'LeftArrow',  action = act.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', action = act.ActivatePaneDirection 'Right' },
  { key = 'UpArrow',    action = act.ActivatePaneDirection 'Up' },
  { key = 'DownArrow',  action = act.ActivatePaneDirection 'Down' },
  { key = 't',          action = act.ActivatePaneDirection 'Left' },
  { key = 'r',          action = act.ActivatePaneDirection 'Right' },
  { key = 'm',          action = act.ActivatePaneDirection 'Up' },
  { key = 'n',          action = act.ActivatePaneDirection 'Down' },
  {
    key = 'p',
    mods = 'ALT',
    action = act.PopKeyTable,
  },
  { key = 'Escape', action = act.PopKeyTable },
  { key = 'Enter',  action = act.PopKeyTable },
}

config.keys = {
  { key = 'Space', mods = 'CTRL', action = act.ActivateCopyMode },
  { key = ',',     mods = 'ALT',  action = herdr_or_wezterm(',', act.SplitVertical { domain = "CurrentPaneDomain" }) },
  { key = '.',     mods = 'ALT',  action = herdr_or_wezterm('.', act.SplitHorizontal { domain = "CurrentPaneDomain" }) },
  { key = 'j',     mods = 'ALT',  action = herdr_or_wezterm('j', act.CloseCurrentPane { confirm = false }) },
  { key = 't',     mods = 'ALT',  action = herdr_or_wezterm('t', act.ActivatePaneDirection 'Left') },
  { key = 'r',     mods = 'ALT',  action = herdr_or_wezterm('r', act.ActivatePaneDirection 'Right') },
  { key = 'm',     mods = 'ALT',  action = herdr_or_wezterm('m', act.ActivatePaneDirection 'Up') },
  { key = 'n',     mods = 'ALT',  action = herdr_or_wezterm('n', act.ActivatePaneDirection 'Down') },
  { key = 'p',     mods = 'ALT',  action = act.ActivateKeyTable { name = 'alt_p_prefix', one_shot = false } },
}

-- Resize panes with Ctrl+Alt+{t,r,m,n} or Ctrl+Alt+arrows, same as Herdr
local resize_keys = {
  { key = 't',          direction = 'Left' },
  { key = 'r',          direction = 'Right' },
  { key = 'm',          direction = 'Up' },
  { key = 'n',          direction = 'Down' },
  { key = 'LeftArrow',  direction = 'Left' },
  { key = 'RightArrow', direction = 'Right' },
  { key = 'UpArrow',    direction = 'Up' },
  { key = 'DownArrow',  direction = 'Down' },
}

for _, resize in ipairs(resize_keys) do
  table.insert(config.keys, {
    key = resize.key,
    mods = 'CTRL|ALT',
    action = herdr_or_wezterm(resize.key, act.AdjustPaneSize { resize.direction, 5 }, 'CTRL|ALT'),
  })
end



local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")
local tabline_opts = {
  options = {
    icons_enabled = true,
    theme = config.colors,
    tabs_enabled = true,
    theme_overrides = {},
    section_separators = {
      left = wezterm.nerdfonts.pl_left_hard_divider,
      right = wezterm.nerdfonts.pl_right_hard_divider,
    },
    component_separators = {
      left = wezterm.nerdfonts.pl_left_soft_divider,
      right = wezterm.nerdfonts.pl_right_soft_divider,
    },
    tab_separators = {
      left = wezterm.nerdfonts.pl_left_hard_divider,
      right = wezterm.nerdfonts.pl_right_hard_divider,
    },
  },
  sections = {
    tabline_a = { 'mode' },
    tabline_b = { 'workspace' },
    tabline_c = { ' ' },
    tab_active = {
      'index',
      { 'parent', padding = 0 },
      '/',
      { 'cwd',    padding = { left = 0, right = 1 } },
      { 'zoomed', padding = 0 },
    },
    tab_inactive = { 'index', { 'process', padding = { left = 0, right = 1 } } },
    tabline_x = { 'ram', 'cpu' },
    tabline_y = {},
    tabline_z = { 'domain' },
  },
  extensions = {},
}

local theme_file = wezterm.home_dir .. '/.config/lowr/current/theme/wezterm.theme.lua'
local ok, apply_theme = pcall(dofile, theme_file)
if ok and type(apply_theme) == 'function' then
  config = apply_theme(config, tabline_opts)
end

tabline.setup(tabline_opts)

-- and finally, return the configuration to wezterm
return config
