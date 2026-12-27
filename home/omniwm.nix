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
        # Scrolling Niri columns are the default window behavior.
        general = { defaultLayoutType = "niri" },

        # Inner gap between tiled windows, in points.
        gaps = { size = 4 },
        outer = { left = 4, right = 4, top = 4, bottom = 4 }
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
    '';
  };
}
