{
  description = "Matt's macOS configuration (dotfiles + Homebrew)";

  inputs = {
    # All Nix packages come from nixpkgs-unstable.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Local checkout of the TinyVoice flake; switch to
    # github:kanix0s/tinyvoice once the flake is pushed.
    tinyvoice = {
      url = "path:/Users/mlabrecque/Development/Tinyvoice";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-darwin,
    home-manager,
    tinyvoice,
    nixvim,
  }: let
    system = "aarch64-darwin";
  in {
    darwinConfigurations."macbook" = nix-darwin.lib.darwinSystem {
      specialArgs = {inherit tinyvoice;};
      modules = [
        home-manager.darwinModules.home-manager
        {home-manager.sharedModules = [nixvim.homeModules.nixvim];}
        ./hosts/macbook/default.nix
        ./modules/homebrew.nix
        ./modules/home-manager.nix
        ./modules/system.nix
      ];
    };

    formatter.${system} = nixpkgs.legacyPackages.${system}.alejandra;

    # `flake-init [template]` in home/zsh.nix runs:
    #   nix flake init -t <this flake>#<template>
    templates = {
      default = {
        description = "Empty per-project dev shell flake";
        path = ./templates/default;
      };
      julia = {
        description = "Julia dev shell";
        path = ./templates/julia;
      };
      go = {
        description = "Go dev shell";
        path = ./templates/go;
      };
      rust = {
        description = "Rust dev shell";
        path = ./templates/rust;
      };
      cpp = {
        description = "C/C++ dev shell";
        path = ./templates/cpp;
      };
      node = {
        description = "Node.js dev shell";
        path = ./templates/node;
      };
      fortran = {
        description = "Fortran dev shell";
        path = ./templates/fortran;
      };
      python = {
        description = "Python dev shell";
        path = ./templates/python;
      };
    };
  };
}
