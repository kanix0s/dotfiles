{ ... }:

{
  # Homebrew is managed declaratively by nix-darwin's homebrew module, which
  # generates the Brewfile at activation time. CLI toolchains are Nix packages
  # in home/packages.nix; this file is casks plus one tool nixpkgs lacks.
  #
  # Note: enabling this module does not install Homebrew itself. Install
  # Homebrew once first (https://brew.sh) if needed.
  homebrew = {
    enable = true;
    user = "mlabrecqu";
    prefix = "/opt/homebrew";

    # Shell integration is handled by home/zsh.nix.
    enableZshIntegration = false;

    taps = [
      {
        name = "can1357/tap";
        trusted = true;
      }
      {
        name = "felixkratz/formulae";
        clone_target = "https://github.com/FelixKratz/homebrew-formulae";
        trusted = true;
      }
      {
        name = "kanix0s/tinyvoice";
        trusted = true;
      }
    ];

    casks = [
      "anki"
      "bitwarden"
      "caffeine"
			"chatgpt"
      "font-caskaydia-cove-nerd-font"
      "ghostty"
      "gimp"
      "helium-browser"
      "musicbrainz-picard"
      "obsidian"
      "prismlauncher"
      "proton-mail-bridge"
      "protonvpn"
      "qbittorrent"
      "rectangle"
      "rex-app"
      "rstudio"
      "steam"
      "tailscale-app"
      "tinycast"
      {
        name = "kanix0s/tinyvoice/tinyvoice";
        trusted = true;
      }
      "vesktop"
      "vlc"
    ];

    # nixpkgs has no lookatmyquant. brew bundle shells out to `uv` on PATH,
    # which after this migration is the Nix package from home/packages.nix.
    extraConfig = ''
      uv "lookatmyquant", source: "git+https://github.com/ShinMegamiBoson/lookatmyquant.git"
    '';

    # Fully declarative: remove Homebrew packages not listed here.
    # ("uninstall" keeps cask data; "zap" also removes cask remnants.)
    onActivation = {
      cleanup = "zap";
      autoUpdate = false;
      upgrade = false;
    };
  };
}
