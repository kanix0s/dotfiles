# Matt's dotfiles

A collection of all the dotfiles that I use daily for developing software on my
Macbook.

## Contents
All dots are managed with my [dotloom]() utility that I have been developing.
- Neovim config
- Rex config
- Ghostty config
- Lazygit config
- ZSH config
- Homebrew package list
- Autoconfiguration script for fast deployment onto new machines

## Neovim setup
### Requirements
- Neovim **0.12+** — the config uses the built-in `vim.pack` package manager and `vim.lsp.enable`.
- `git` (used by `vim.pack` to fetch plugins).
- A [Nerd Font](#fonts) — the statusline pulls file-type icons from `mini.icons`.
- LSP binaries are installed separately; `nvim-lspconfig` only ships the client configs. The config enables `gopls`, `clangd`, `pyright`, `julials`, and `fortls`, so install the ones you need:
  - `gopls` — in the [`Brewfile`](Brewfile); or `go install golang.org/x/tools/gopls@latest` without it
  - `clangd` — deliberately not in the `Brewfile` (it ships `gcc` instead); `brew install llvm` if you need it
  - `pyright` — in the [`Brewfile`](Brewfile) via its `npm` stanza
  - `julials` — Julia itself comes from `juliaup` in the `Brewfile`; then inside Julia: `using Pkg; Pkg.add("LanguageServer")`
  - `fortls` — in the [`Brewfile`](Brewfile) via its `uv` stanza; otherwise `uv tool install fortls`

## Terminal Setup (Ghostty + Rex)

Both apps are installed by the [`Brewfile`](Brewfile) — the `ghostty` and `rex-app` casks. Their configs aren't in this repo yet (they're listed under *Contents* as planned). What a terminal needs for the rest of these dotfiles to work:

- A terminal that renders Nerd Fonts (Ghostty works out of the box) so Starship and the Neovim statusline glyphs display correctly.
- macOS default shell is zsh; `.zprofile` / `.zshrc` handle Homebrew, the prompt, and completions (see [Shell setup](#shell-setup)).

## Fonts
Installed via the `font-caskaydia-cove-nerd-font` cask in the [`Brewfile`](Brewfile).

- The Starship config and the Neovim statusline use Nerd Font glyphs (file icons, package/OS symbols, separators). 

## Shell setup
Everything below is installed by the [`Brewfile`](Brewfile) (`brew bundle`): `starship`, `bat`, `ripgrep`, `fzf`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, and `pnpm`.

### `.zprofile`
Runs `brew shellenv` for zsh so Homebrew is on `PATH`. Falls back to `/opt/homebrew/bin/brew`, then `/usr/local/bin/brew`, if `brew` isn't on `PATH` yet.

### `.zshrc`
- Re-sources `.zprofile` when Homebrew variables are missing (non-login interactive shells may not have run it).
- Prepends Homebrew's `share/zsh/site-functions` to `fpath` and runs `compinit`.
- Initializes the Starship prompt (`eval "$(starship init zsh)"`).
- Aliases: `ll`, `vim`/`nv` → `nvim`, `cat` → `bat`, `grep` → `rg`, `nrd` → `pnpm run dev`, `cdzk`/`cdd`/`cdh` shortcuts, `oc` → `opencode mini`, `dev` → `ssh lima-dev`.
- Loads `zsh-autosuggestions`, then `zsh-syntax-highlighting` (must load last in ZLE setup), both from Homebrew.
- Adds pnpm's `PNPM_HOME/bin` to `PATH`.


