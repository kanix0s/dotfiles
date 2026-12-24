{
  description = "Julia dev shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          julia
          # Add Julia packages from nixpkgs with:
          #   (julia.withPackages [ "Plots" "DataFrames" ])
        ];
      };
    };
}
