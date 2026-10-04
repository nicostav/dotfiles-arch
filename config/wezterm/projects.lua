-- ============================================================
--  WezTerm Project Launcher Template
--  Copy this file to ~/.config/wezterm/projects.lua
--  Then add to your wezterm.lua:
--    local projects = require("projects")
--    projects.setup(config)
-- ============================================================

local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

-- ============================================================
--  PROJECTS
--  Each project defines:
--    name  — shown in the picker, becomes the workspace name
--    cwd   — root directory of the project (use "file:///path")
--    tabs  — list of tabs to open, each with:
--      name   — tab title
--      panes  — list of panes, each with:
--        cwd       — directory for this pane (use "file:///path", optional)
--        cmd       — command to run on startup (optional)
--        size      — fraction of space this pane takes (optional, 0.0-1.0)
--        direction — "Right" or "Bottom" for splits (first pane is always root)
--
--  NOTE on cwd:
--    The first pane's cwd is passed to spawn_window/spawn_tab directly.
--    All subsequent panes pass cwd to pane:split().
--    All splits are created before any commands are sent, so a cmd
--    in the first pane cannot pollute the cwd of later splits.
-- ============================================================

-- wezterm.home_dir resolves the current user's actual home directory
-- (e.g. /home/kali), so paths built from it work regardless of username.
-- Falls back to $HOME if wezterm.home_dir is unset in this environment.
local home = wezterm.home_dir or os.getenv("HOME")
local oscp_root = home .. "/oscp/"
local testproject_root = home .. "/workspace/"
wezterm.log_info("projects.lua: home = " .. tostring(home))
wezterm.log_info("projects.lua: oscp_root = " .. tostring(oscp_root))

local projects = {

  -- ── Example project: a Python project ────────────────────
  {
    name = "testproject",
    cwd  = testproject_root,
    tabs = {
      {
        name  = "editor",
        panes = {
          { cmd = "nvimm" },
          { direction = "Right", size = 0.35 },
        },
      },
      {
        name  = "run",
        panes = {
          { direction = "Bottom", size = 0.3 },
        },
      },
    },
  },

  -- ── OSCP ───────────────────────────────────────────────────
  {
    name = "oscp",
    cwd  = oscp_root,
    tabs = {
      { name = "attacker",    panes = { {} } },
      {
        name  = "fileshare",
        panes = {
          { cmd = "miniserve . --upload-files -p443" },
          {
            direction = "Right",
            size      = 0.5,
            cwd       = oscp_root .. "ligolo/",
            cmd       = "./ligolo-proxy-unix -selfcert -laddr 0.0.0.0:8989 -api-laddr 127.0.0.1:8081",
          },
        },
      },
      { name = "ad",          panes = { { cwd = oscp_root .. "ad/" } } },
      { name = "standalone1", panes = { { cwd = oscp_root .. "standalone1/" } } },
      { name = "standalone2", panes = { { cwd = oscp_root .. "standalone2/" } } },
      { name = "standalone3", panes = { { cwd = oscp_root .. "standalone3/" } } },
    },
  },

  -- ── Add your own projects below ───────────────────────────
  -- {
  --   name = "myproject",
  --   cwd  = "file:///home/user/projects/myproject",
  --   tabs = {
  --     {
  --       name  = "editor",
  --       panes = {
  --         { cwd = "file:///home/user/projects/myproject", cmd = "nvim ." },
  --         { direction = "Right", size = 0.35 },
  --       },
  --     },
  --   },
  -- },

}

-- ============================================================
--  LAUNCHER INTERNALS
-- ============================================================

local function projects_by_name()
  local t = {}
  for _, p in ipairs(projects) do
    t[p.name] = p
  end
  return t
end

-- Spawn all panes first, then send commands.
-- root_pane is already created by spawn_window/spawn_tab with the
-- correct cwd, so we only split panes 2+ here.
local function open_tab(tab_def, root_pane, fallback_cwd)
  -- Step 1: create all splits and collect handles
  local pane_handles = { root_pane }
  local parent = root_pane

  for pane_idx = 2, #tab_def.panes do
    local pane_def = tab_def.panes[pane_idx]
    local new_pane = parent:split({
      direction = pane_def.direction or "Right",
      size      = pane_def.size or 0.5,
      cwd       = pane_def.cwd or fallback_cwd,
    })
    table.insert(pane_handles, new_pane)
  end

  -- Step 2: send commands now that all cwds are locked in
  for pane_idx, pane_handle in ipairs(pane_handles) do
    local pane_def = tab_def.panes[pane_idx]
    if pane_def and pane_def.cmd then
      pane_handle:send_text(pane_def.cmd .. "\n")
    end
  end
end

local function open_project(project)
  wezterm.log_info("open_project: starting " .. project.name)
  local first_window = nil

  for tab_idx, tab_def in ipairs(project.tabs) do
    local tab_cwd = tab_def.cwd or project.cwd

    -- The first pane's cwd must be passed to spawn_window/spawn_tab
    -- because the root pane is created there, not in open_tab.
    local first_pane_cwd = (tab_def.panes[1] and tab_def.panes[1].cwd) or tab_cwd

    if tab_idx == 1 then
      local _, root_pane, window = wezterm.mux.spawn_window({
        workspace = project.name,
        cwd       = first_pane_cwd,
      })
      first_window = window

      open_tab(tab_def, root_pane, project.cwd)

      if tab_def.name then
        wezterm.sleep_ms(100)
        root_pane:tab():set_title(tab_def.name)
      end

    else
      if first_window then
        local mux_tab, root_pane = first_window:spawn_tab({
          cwd = first_pane_cwd,
        })

        open_tab(tab_def, root_pane, project.cwd)

        if tab_def.name then
          wezterm.sleep_ms(100)
          mux_tab:set_title(tab_def.name)
        end
      end
    end
  end

  wezterm.mux.set_active_workspace(project.name)
  wezterm.log_info("open_project: done, switched to " .. project.name)
end

local function project_picker(window, pane)
  local choices = {}
  for _, project in ipairs(projects) do
    table.insert(choices, { label = project.name })
  end

  window:perform_action(
    act.InputSelector({
      title   = "Open project",
      choices = choices,
      fuzzy   = true,
      action  = wezterm.action_callback(function(win, active_pane, id, label)
        wezterm.log_info("InputSelector callback fired")
        wezterm.log_info("  id    = " .. tostring(id))
        wezterm.log_info("  label = " .. tostring(label))

        if not label or label == "" then return end

        local lookup  = projects_by_name()
        local project = lookup[label]
        if not project then return end

        -- If workspace already exists just switch to it
        for _, ws in ipairs(wezterm.mux.get_workspace_names()) do
          if ws == project.name then
            win:perform_action(
              act.SwitchToWorkspace({ name = project.name }),
              active_pane
            )
            return
          end
        end

        open_project(project)
      end),
    }),
    pane
  )
end

-- ============================================================
--  SETUP
--  Call projects.setup(config) in your wezterm.lua.
--  Alt+O opens the project picker.
-- ============================================================

function M.setup(config)
  config.keys = config.keys or {}

  table.insert(config.keys, {
    key    = "o",
    mods   = "ALT",
    action = wezterm.action_callback(function(win, active_pane)
      wezterm.log_info("Alt+O: opening project picker")
      project_picker(win, active_pane)
    end),
  })
end

return M