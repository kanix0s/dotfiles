{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Machine / user identity.
  # Note: the username (mlabrecqu) differs from the home directory name (mlabrecque).
  system.primaryUser = "mlabrecqu";
  users.users.mlabrecqu = {
    name = "mlabrecqu";
    home = "/Users/mlabrecque";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # Nix itself.
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@admin" ];
  };
  nix.gc = {
    automatic = true;
    interval = { Weekday = 0; Hour = 3; Minute = 0; };
    options = "--delete-older-than 30d";
  };

  # Last nix-darwin release this configuration is compatible with.
  system.stateVersion = 7;
}
