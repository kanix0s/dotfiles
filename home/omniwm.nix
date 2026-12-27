{...}: {
  # OmniWM is installed from the official Homebrew cask (modules/homebrew.nix).
  # It reads Luau settings from ~/.config/omniwm/ and reloads on save. The
  # Settings window rewrites settings.luau in place, replacing the symlink
  # with a regular file, so force = true lets the next switch relink this
  # declarative copy; mirror any GUI change you want to keep back into it.
  xdg.configFile."omniwm/settings.luau" = {
    force = true;
    text = ''
      --!strict

      local settings: OmniWMSettings = {
        -- Scrolling Niri columns are the default window behavior.
        general = { defaultLayoutType = "niri" },

        -- 4pt gaps between tiled windows and at the screen edges.
        gaps = {
          size = 4,
          outer = { left = 4, right = 4, top = 4, bottom = 4 },
        },

        -- No border around the focused window.
        borders = { enabled = false },

        -- Routing map for directional focus, window moves and mouse warp:
        -- the DELL S2725QS sits above the built-in display on the desk
        -- (gridRow 0 is the top). macOS keeps its own arrangement for
        -- window placement.
        routing = {
          mode = "custom",
          arrangements = {
            {
              id = "07A97550-DB99-405C-9AAE-FA9EE24D4470",
              monitors = {
                { gridColumn = 0, gridRow = 0, monitorName = "DELL S2725QS" },
                { gridColumn = 0, gridRow = 1, monitorName = "Built-in Retina Display" },
              },
            },
          },
        },

        -- No workspace bar: keep the standard macOS menu bar visible.
        workspaceBar = { enabled = false },
      }

      return settings
    '';
  };

  # Vim-style navigation, from the official init.luau recipes at
  # https://omniwm.app/config/init-luau/ : Option+H/J/K/L focus and
  # Option+Shift+H/J/K/L move windows, mirroring the Option+arrows defaults.
  # Script shortcuts take precedence over saved ones, so Option+Shift+L now
  # moves right instead of toggling the workspace layout (still reachable
  # from the command palette).
  xdg.configFile."omniwm/init.luau" = {
    force = true;
    text = ''
      local wm = omniwm
      local function bind(letter: string, direction: "left" | "down" | "up" | "right")
        wm.keymap.set("Option+" .. letter, wm.cmd.focus(direction))
        wm.keymap.set("Option+Shift+" .. letter, wm.cmd.move(direction))
      end
      bind("H", "left")
      bind("J", "down")
      bind("K", "up")
      bind("L", "right")

      -- Cmd+H would hide the focused app's windows. OmniWM consumes bound
      -- presses before apps see them, so an empty callback deadens the
      -- shortcut system-wide (the Hide menu item still works by mouse).
      wm.keymap.set("Command+H", function() end, { label = "No-op (Cmd+H hide)" })
    '';
  };
}
