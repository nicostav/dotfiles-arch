-- ============================================================
--  WezTerm Configuration
--  Style:      Tokyo Night
--  Setup:      i3 / Hyprland safe — modifier is Alt
--  Persistence: resurrect.wezterm (auto-save every 5 minutes)
-- ============================================================

local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- ============================================================
--  RESURRECT PLUGIN
--  All persistence functions live under resurrect.state_manager
-- ============================================================

local resurrect = wezterm.plugin.require("https://github.com/MLFlexer/resurrect.wezterm")

-- Auto-save all workspaces/windows/tabs every 5 minutes
resurrect.state_manager.periodic_save({
  interval_seconds = 300,
  save_tabs        = true,
  save_windows     = true,
  save_workspaces  = true,
})

-- Auto-restore last workspace state on launch
wezterm.on("gui-startup", resurrect.state_manager.resurrect_on_gui_startup)

-- ============================================================
--  FONT
-- ============================================================

config.font = wezterm.font_with_fallback({
  { family = "JetBrains Mono Nerd Font", weight = "Regular" },
  { family = "Noto Color Emoji" },
})
config.font_size = 12.0
config.line_height = 1.2
config.freetype_load_target = "Light"
config.freetype_render_target = "HorizontalLcd"

-- ============================================================
--  COLOR SCHEME
-- ============================================================

config.color_scheme = "Tokyo Night"

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_max_width = 32

config.colors = {
  tab_bar = {
    background         = "#1a1b26",
    active_tab         = { bg_color = "#7aa2f7", fg_color = "#1a1b26", intensity = "Bold" },
    inactive_tab       = { bg_color = "#1a1b26", fg_color = "#565f89" },
    inactive_tab_hover = { bg_color = "#24283b", fg_color = "#a9b1d6" },
    new_tab            = { bg_color = "#1a1b26", fg_color = "#565f89" },
    new_tab_hover      = { bg_color = "#24283b", fg_color = "#7aa2f7" },
  },
}

-- ============================================================
--  WINDOW
-- ============================================================

config.window_padding            = { left = 8, right = 8, top = 6, bottom = 6 }
config.window_background_opacity = 0.97
config.window_decorations        = "NONE"
config.enable_scroll_bar         = false
config.scrollback_lines          = 10000

-- ============================================================
--  CURSOR
-- ============================================================

config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate    = 500

-- ============================================================
--  BELL
-- ============================================================

config.audible_bell = "Disabled"
config.visual_bell  = {
  fade_in_duration_ms  = 0,
  fade_out_duration_ms = 0,
  target               = "CursorColor",
}

-- ============================================================
--  PERFORMANCE
-- ============================================================

config.max_fps       = 120
config.animation_fps = 60

-- ============================================================
--  STATUS BAR
-- ============================================================

wezterm.on("update-right-status", function(window, _)
  local workspace = window:active_workspace()
  local time      = wezterm.strftime("%H:%M")
  window:set_right_status(wezterm.format({
    { Foreground = { Color = "#565f89" } }, { Text = " " .. workspace .. "  " },
    { Foreground = { Color = "#3b4261" } }, { Text = time .. " " },
  }))
end)

wezterm.on("format-tab-title", function(tab, _, _, _, _, _)
  local title = tab.tab_title
  if not title or #title == 0 then
    title = tab.active_pane.title
  end
  local idx = tostring(tab.tab_index + 1)
  return " " .. idx .. ": " .. title .. " "
end)

-- ============================================================
--  KEY BINDINGS  —  Alt+key
-- ============================================================

config.keys = {

  -- ── Tabs ──────────────────────────────────────────────────
  --  Alt+T           new tab
  --  Alt+W           close tab
  --  Alt+1-5         jump to tab by number
  --  Alt+N           next tab
  --  Alt+P           previous tab
  --  Alt+R           rename current tab
  { key = "t", mods = "ALT", action = act.SpawnTab("CurrentPaneDomain") },
  { key = "w", mods = "ALT", action = act.CloseCurrentTab({ confirm = true }) },
  { key = "1", mods = "ALT", action = act.ActivateTab(0) },
  { key = "2", mods = "ALT", action = act.ActivateTab(1) },
  { key = "3", mods = "ALT", action = act.ActivateTab(2) },
  { key = "4", mods = "ALT", action = act.ActivateTab(3) },
  { key = "5", mods = "ALT", action = act.ActivateTab(4) },
  { key = "n", mods = "ALT", action = act.ActivateTabRelative(1) },
  { key = "p", mods = "ALT", action = act.ActivateTabRelative(-1) },
  { key = "r", mods = "ALT",
    action = act.PromptInputLine({
      description = "Rename tab:",
      action = wezterm.action_callback(function(win, _, line)
        if line then win:active_tab():set_title(line) end
      end),
    }),
  },

  -- ── Pane splitting ────────────────────────────────────────
  --  Alt+\           split right  (vertical divider)
  --  Alt+-           split down   (horizontal divider)
  --  Alt+X           close current pane
  --  Alt+Z           zoom pane (fullscreen toggle)
  { key = "|", mods = "ALT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "-",  mods = "ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "x",  mods = "ALT", action = act.CloseCurrentPane({ confirm = true }) },
  { key = "z",  mods = "ALT", action = act.TogglePaneZoomState },

  -- ── Pane navigation (vim hjkl) ────────────────────────────
  --  Alt+H/J/K/L     move focus between panes
  { key = "h", mods = "ALT", action = act.ActivatePaneDirection("Left") },
  { key = "j", mods = "ALT", action = act.ActivatePaneDirection("Down") },
  { key = "k", mods = "ALT", action = act.ActivatePaneDirection("Up") },
  { key = "l", mods = "ALT", action = act.ActivatePaneDirection("Right") },

  -- ── Pane resizing ─────────────────────────────────────────
  --  Alt+Shift+H/J/K/L   resize pane in that direction
  { key = "H", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Left",  5 }) },
  { key = "J", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Down",  5 }) },
  { key = "K", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Up",    5 }) },
  { key = "L", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Right", 5 }) },

  -- ── Workspaces ────────────────────────────────────────────
  --  Alt+S           workspace switcher (fuzzy picker)
  --  Alt+C           create new named workspace
  --  Alt+[           previous workspace
  --  Alt+]           next workspace
  { key = "s", mods = "ALT",
    action = act.ShowLauncherArgs({ flags = "WORKSPACES", title = "Switch workspace" }),
  },
  { key = "c", mods = "ALT",
    action = act.PromptInputLine({
      description = "New workspace name:",
      action = wezterm.action_callback(function(win, _, line)
        if line and #line > 0 then
          win:perform_action(act.SwitchToWorkspace({ name = line }), win:active_pane())
        end
      end),
    }),
  },
  { key = "[", mods = "ALT", action = act.SwitchWorkspaceRelative(-1) },
  { key = "]", mods = "ALT", action = act.SwitchWorkspaceRelative(1) },

  -- ── Tab reordering ────────────────────────────────────────
  --  Alt+Shift+P     move current tab left
  --  Alt+Shift+N     move current tab right
  { key = "P", mods = "ALT|SHIFT", action = act.MoveTabRelative(-1) },
  { key = "N", mods = "ALT|SHIFT", action = act.MoveTabRelative(1) },

  -- ── Resurrect — manual save & restore ────────────────────
  --  Alt+Shift+S     manually save current WORKSPACE now
  --  Alt+Shift+T     manually save current TAB only
  --  Alt+Shift+O     open fuzzy picker to restore any saved state
  --  Alt+Shift+D     open fuzzy picker to delete a saved state
  { key = "S", mods = "ALT|SHIFT",
    action = wezterm.action_callback(function(_, _)
      resurrect.state_manager.save_state(
        resurrect.workspace_state.get_workspace_state()
      )
    end),
  },
  { key = "T", mods = "ALT|SHIFT",
    action = resurrect.tab_state.save_tab_action(),
  },
  { key = "O", mods = "ALT|SHIFT",
    action = wezterm.action_callback(function(win, pane)
      resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id, _)
        local type = string.match(id, "^([^/]+)")
        id         = string.match(id, "([^/]+)$")
        id         = string.match(id, "(.+)%..+$")
        local opts = {
          relative        = true,
          restore_text    = true,
          on_pane_restore = resurrect.tab_state.default_on_pane_restore,
        }
        if type == "workspace" then
          local state = resurrect.state_manager.load_state(id, "workspace")
          resurrect.workspace_state.restore_workspace(state, opts)
        elseif type == "window" then
          local state = resurrect.state_manager.load_state(id, "window")
          resurrect.window_state.restore_window(pane:window(), state, opts)
        elseif type == "tab" then
          local state = resurrect.state_manager.load_state(id, "tab")
          resurrect.tab_state.restore_tab(pane:tab(), state, opts)
        end
      end, {
        show_state_with_date = true,
        date_format           = "%d-%m-%Y %H:%M:%S",
      })
    end),
  },

  --  Alt+Shift+D     delete a saved state via fuzzy picker
  { key = "D", mods = "ALT|SHIFT",
    action = wezterm.action_callback(function(win, pane)
      resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id, _)
        resurrect.state_manager.delete_state(id)
      end, {
        title               = "Delete State",
        description         = "Select State to Delete and press Enter = accept, Esc = cancel, / = filter",
        fuzzy_description   = "Search State to Delete: ",
        is_fuzzy            = true,
        show_state_with_date = true,
        date_format           = "%d-%m-%Y %H:%M:%S",
      })
    end),
  },

  -- ── Copy / Paste ──────────────────────────────────────────
  --  Alt+Y           copy selection
  --  Alt+V           paste
  --  Ctrl+Shift+C/V  also still work (WezTerm defaults)
  { key = "y", mods = "ALT", action = act.CopyTo("ClipboardAndPrimarySelection") },
  { key = "v", mods = "ALT", action = act.PasteFrom("Clipboard") },

  -- ── Scrollback & search ───────────────────────────────────
  --  Alt+U           scroll up half page
  --  Alt+D           scroll down half page
  --  Alt+/           search scrollback
  { key = "u", mods = "ALT", action = act.ScrollByPage(-0.5) },
  { key = "d", mods = "ALT", action = act.ScrollByPage(0.5) },
  { key = "/", mods = "ALT", action = act.Search("CurrentSelectionOrEmptyString") },

  -- ── Font size ─────────────────────────────────────────────
  { key = "=", mods = "ALT", action = act.IncreaseFontSize },
  { key = "_", mods = "ALT", action = act.DecreaseFontSize },
  { key = "0", mods = "ALT", action = act.ResetFontSize },

  -- ── Misc ──────────────────────────────────────────────────
  { key = "?", mods = "ALT", action = act.ActivateCommandPalette },
}

-- Right-click pastes from primary selection (X11 style)
config.mouse_bindings = {
  {
    event  = { Down = { streak = 1, button = "Right" } },
    mods   = "NONE",
    action = act.PasteFrom("PrimarySelection"),
  },
}

-- Configure keepass ssh agent
config.set_environment_variables = {
  SSH_AUTH_SOCK = '/run/user/1000/keepassxc-ssh-agent.socket',
}

-- Import Projects Functionality
local projects = require("projects")
projects.setup(config)

-- ============================================================
return config