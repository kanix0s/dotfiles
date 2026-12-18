# Matt's dotfiles

A collection of all the dotfiles that I use daily for developing software on my
Macbook.

## Contents
All dotfiles are managed with [Dotloom](https://github.com/kanix0s/dotloom).
- Neovim config
- Rex config
- Ghostty config
- Lazygit config
- ZSH config
- Homebrew package list
- Bootstrap script for setting up a new Mac

## Bootstrap a new Mac

From a regular clone of this repo on an Apple Silicon Mac running macOS 26 or later:

```sh
./bootstrap.sh
```

Run it as your own user, not with `sudo`. If the Xcode Command Line Tools are missing, click **Install** in the macOS prompt. The script waits up to 45 minutes and continues automatically once the tools are ready. It installs Homebrew if needed, installs the [`Brewfile`](Brewfile) without requesting upgrades, builds Dotloom into `~/.local/bin` if needed, and applies the deployment pinned in [`commit_history.toml`](commit_history.toml). It does not run `dotloom sync` or make Git commits. You can rerun it after fixing a failed step.

The checked-in manifest uses `/Users/mlabrecque`. For another account, update the absolute targets in `dotfiles.toml` and publish a new pin before running the script. When publishing changes to managed files, run `DOTLOOM_HOME="$PWD" ~/.local/bin/dotloom sync` from the repo, then commit and push the updated `commit_history.toml` along with any commits it references. A fresh clone can only apply a published pin. Keep the clone in place: deployed dotfiles link to snapshots in its `.git/dotloom` directory.

Open a new login terminal when setup finishes. App sign-ins and macOS permissions (such as Accessibility for OmniWM) still need to be configured manually.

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


