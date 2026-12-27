{pkgs, ...}: {
  # CLI toolchains. These used to be Homebrew formulae; nixpkgs-unstable
  # (the flake input) provides them instead. GUI apps stay in
  # modules/homebrew.nix.
  #
  # Names that differ from the old formula:
  #   clang-build-analyzer -> clangbuildanalyzer (binary: ClangBuildAnalyzer)
  #   tree-sitter-cli      -> tree-sitter        (binary: tree-sitter)
  #   juliaup              -> julia              (pinned julia, no juliaup multiplexer)
  #   python@3.15          -> python315          (binary: python3.15, not python3)
  #   npm "pyright"        -> pyright
  #   uv "fortls"          -> fortls
  #   npm "cf"             -> cf
  # pytorch was dropped: torch for Python 3.15 is not in the binary cache.
  home.packages = with pkgs; [
    bat
    btop
    cf
    colima
    docker
    fastfetch
    fd
    ffmpeg
    fnm
    fzf
    gcc
    git
    git-filter-repo
    neovim
    opencode
    ripgrep
    tinymist
    tinyvoice-app
    tree
    tree-sitter
    typst
    websocat
  ];
}
