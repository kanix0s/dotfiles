{...}: {
  imports = [
    ./packages.nix
    ./direnv.nix
    ./zsh.nix
    ./starship.nix
    ./nvim.nix
    ./omniwm.nix
  ];

  home = {
    username = "mlabrecqu";
    homeDirectory = "/Users/mlabrecque";
    stateVersion = "27.05";
  };
}
