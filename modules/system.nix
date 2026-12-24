{ ... }:

{
  # macOS defaults. These mirror the previous machine's settings where known;
  # add/remove freely.
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 30;
      KeyRepeat = 5;
    };

    dock = {
      autohide = true;
      orientation = "left";
      tilesize = 39;
      show-recents = false;
      mru-spaces = false;
    };

    finder = {
      FXPreferredViewStyle = "clmv";
    };

    spaces.spans-displays = false;
  };
}
