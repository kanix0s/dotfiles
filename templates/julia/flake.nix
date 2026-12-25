{
  description = "Julia dev shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          (pkgs.julia-bin.withPackages [ "LanguageServer" ])
        ];
        # Keep Pkg writes in the project even before it has a Project.toml.
        shellHook = ''
          export JULIA_PROJECT="$PWD"
        '';
      };
    };
}
