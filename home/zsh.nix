{ config, lib, ... }:

{
  programs.zsh = {
    enable = true;

    # Keep the classic ~/.zshrc / ~/.zprofile locations.
    dotDir = config.home.homeDirectory;

    enableCompletion = true;

    # These come from nixpkgs-unstable via Home Manager instead of Homebrew.
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ll = "ls -l";
      vim = "nvim";
      nv = "nvim";
      cat = "bat";
      grep = "rg";
      nrd = "pnpm run dev";
      cdzk = ''cd "$HOME/Documents/zettelkasten"'';
      cdd = ''cd "$HOME/Development"'';
      cdh = ''cd "$HOME/Homework"'';
      pp = "pi -p";
    };

    # Homebrew shellenv for login shells.
    profileExtra = ''
      if (( $+commands[brew] )); then
        eval "$(brew shellenv zsh)"
      elif [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv zsh)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv zsh)"
      fi
    '';

    # Ordered early so it runs before Home Manager's compinit, autosuggestions,
    # starship, and syntax highlighting.
    initContent = lib.mkOrder 400 ''
      # Non-login interactive shells may not have run .zprofile.
      if [[ -z ''${HOMEBREW_PREFIX:-} ]] || ! (( $+commands[brew] )); then
        source "$HOME/.zprofile"
      fi

      if [[ -n ''${HOMEBREW_PREFIX:-} ]]; then
        typeset -U fpath
        fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" "''${fpath[@]}")
      fi

      # Scaffold a per-project flake from templates/ in the dotfiles repo.
      # Usage: flake-init [template]   (default: default)
      flake-init() {
        local tpl="''${1:-default}"
        nix flake init -t "$HOME/Development/dotfiles#''${tpl}"
      }
    '';
  };

  home.sessionVariables = {
    PNPM_HOME = "${config.home.homeDirectory}/Library/pnpm";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/Library/pnpm/bin"
  ];
}
