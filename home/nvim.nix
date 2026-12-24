{ ... }:

{
  # Neovim config stays a repo source file, managed declaratively in the Nix store.
  home.file.".config/nvim/init.lua".source = ../init.lua;
}
