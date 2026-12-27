{tinyvoice, ...}: {
  # TinyVoice is built from its own flake (../Tinyvoice). Its overlay adds
  # tinyvoice-app (the .app bundle), tinyvoice (CLI), whisper-cli and
  # apple-cleanup to pkgs.
  nixpkgs.overlays = [tinyvoice.overlays.default];

  home-manager = {
    # Use the same nixpkgs-unstable instance as nix-darwin for all HM packages.
    useGlobalPkgs = true;
    useUserPackages = true;

    # Existing files (e.g. old symlinks) are moved aside instead of aborting.
    backupFileExtension = "hm-backup";
    overwriteBackup = true;

    users.mlabrecqu = import ../home;
  };
}
