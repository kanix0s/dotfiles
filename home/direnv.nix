{ ... }:

{
  # direnv + nix-direnv so `.envrc` (`use flake`) loads per-project dev shells.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
    silent = true;
  };
}
