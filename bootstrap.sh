#!/bin/bash
# Compatible with the Bash that ships with macOS.
set -euo pipefail

die() { printf 'bootstrap: %s\n' "$*" >&2; exit 1; }

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  printf 'Usage: %s\nInstall the Brewfile and apply the pinned dotfiles on macOS. Run as your own user, not with sudo.\n' "$0"
  exit 0
fi
[[ $# -eq 0 ]] || die 'No arguments expected; see --help.'
[[ $(uname -s) == Darwin ]] || die 'This script is for macOS only.'
[[ $EUID -ne 0 ]] || die 'Run as your own user, not with sudo.'
[[ $(uname -m) == arm64 ]] || die 'Use a native Apple Silicon terminal; the Brewfile includes arm64-only apps.'
macos_version=$(/usr/bin/sw_vers -productVersion)
[[ ${macos_version%%.*} -ge 26 ]] || die 'The Brewfile requires macOS 26 or later (OmniWM).'

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd -- "$repo_dir"
[[ -d .git && -f Brewfile && -f dotfiles.toml && -f commit_history.toml ]] ||
  die 'Run this script from a regular clone of the dotfiles repo.'

if ! /usr/bin/xcrun --find clang >/dev/null 2>&1; then
  printf 'Requesting the Xcode Command Line Tools. Click Install in the macOS prompt.\n'
  /usr/bin/xcode-select --install ||
    die 'Could not open the installer. Finish installing the Command Line Tools, then rerun this script.'
  printf 'Waiting for the Command Line Tools to finish installing (up to 45 minutes)...\n'
  deadline=$((SECONDS + 45 * 60))
  until /usr/bin/xcrun --find clang >/dev/null 2>&1; do
    [[ $SECONDS -lt $deadline ]] ||
      die 'Timed out waiting for the Command Line Tools. Finish installing them, then rerun this script.'
    sleep 5
  done
fi

# Dotloom applies the committed snapshot named by the last entry, not HEAD.
# Its generated history and manifest use single-quoted TOML strings.
pin=$(awk -F "'" '/^commit[[:space:]]*=/ { pin = $2 } END { print pin }' commit_history.toml)
[[ $pin =~ ^[0-9a-f]{40}$ ]] || die 'Missing or invalid Dotloom deployment pin in commit_history.toml.'
git cat-file -e "$pin^{commit}" 2>/dev/null || die "Pinned commit $pin is missing. Fetch the dotfiles repo's history first."
manifest=$(git show "$pin:dotfiles.toml") || die 'The pinned commit does not contain dotfiles.toml.'
git diff --quiet "$pin" -- dotfiles.toml ||
  die 'The manifest differs from the deployment pin. Sync and commit commit_history.toml before bootstrapping.'

if ! awk -F "'" -v home="$HOME/" '
  /^[[:space:]]*target[[:space:]]*=/ { seen = 1; if (index($2, home) != 1) bad = 1 }
  END { exit (!seen || bad) }
' <<< "$manifest"; then
  die "The pinned dotfiles have targets outside $HOME. Update the manifest and publish a new pin for this account first."
fi

tmp_dir=''
brew_bin=/opt/homebrew/bin/brew
if [[ ! -x $brew_bin ]]; then
  printf 'Installing Homebrew (the installer may ask for your password)...\n'
  installer_url=https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
  tmp_dir=$(mktemp -d)
  trap 'rm -rf -- "$tmp_dir"' EXIT
  /usr/bin/curl -fsSL "$installer_url" -o "$tmp_dir/homebrew-install.sh"
  /bin/bash "$tmp_dir/homebrew-install.sh"
  [[ -x $brew_bin ]] || die 'Homebrew was not installed at /opt/homebrew/bin/brew.'
fi
brew_env=$("$brew_bin" shellenv bash)
eval "$brew_env"

printf 'Installing packages from %s/Brewfile...\n' "$repo_dir"
"$brew_bin" bundle install --no-upgrade --file="$repo_dir/Brewfile" ||
  die 'Homebrew Bundle failed. Resolve the errors above and rerun; dotfiles were not applied.'

# Dotloom declares its module as "dotloom", so go install github.com/...@... does not work.
dotloom_bin="$HOME/.local/bin/dotloom"
if [[ ! -x $dotloom_bin ]]; then
  printf 'Building Dotloom...\n'
  dotloom_rev=f2abb17c5039ef8dfe0c02fc938dd4b229fd73de
  if [[ -z $tmp_dir ]]; then
    tmp_dir=$(mktemp -d)
    trap 'rm -rf -- "$tmp_dir"' EXIT
  fi
  src="$tmp_dir/dotloom"
  git init -q "$src"
  git -C "$src" fetch -q --depth 1 https://github.com/kanix0s/dotloom.git "$dotloom_rev"
  git -C "$src" checkout -q --detach FETCH_HEAD
  (cd "$src" && GOWORK=off go build -o "$tmp_dir/dotloom-bin" .)
  mkdir -p "$(dirname -- "$dotloom_bin")"
  /usr/bin/install -m 0755 "$tmp_dir/dotloom-bin" "$dotloom_bin"
fi

printf 'Applying Dotloom deployment %s...\n' "$pin"
DOTLOOM_HOME="$repo_dir" "$dotloom_bin" apply ||
  die "Dotloom apply failed. Check the error above and make sure $dotloom_bin supports 'apply'."
printf 'Setup complete. Open a new login terminal to load your shell config.\n'
