{ ... }:

{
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
