# Non-login interactive shells may not have run .zprofile.
if [[ -z ${HOMEBREW_PREFIX:-} ]] || ! (( $+commands[brew] )); then
  source "${${(%):-%x}:A:h}/zprofile"
fi

if [[ -n ${HOMEBREW_PREFIX:-} ]]; then
  typeset -U fpath
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" "${fpath[@]}")
fi
autoload -Uz compinit
compinit

eval "$(starship init zsh)"

alias ll='ls -l'
alias vim='nvim'
alias nv='nvim'
alias cat='bat'
alias grep='rg'
alias nrd='pnpm run dev'
alias cdzk='cd "$HOME/Documents/zettelkasten"'
alias cdd='cd "$HOME/Development"'
alias cdh='cd "$HOME/Homework"'
alias oc='opencode mini'
alias dev="ssh lima-dev"

if [[ -n ${HOMEBREW_PREFIX:-} ]]; then
  if [[ -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  fi
  # Syntax highlighting must load after other ZLE setup.
  if [[ -r "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  fi
fi

# pnpm
export PNPM_HOME='/Users/mlabrecque/Library/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
