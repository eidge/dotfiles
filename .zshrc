# Enviroment variables
export PATH="${HOMEBREW_PREFIX}/opt/openssl/bin:$PATH"
export EDITOR=nvim

bindkey -e

# Keep secrets gitignored
source $HOME/.secrets

if [[ -f "/opt/homebrew/bin/brew" ]] then
  # If you're using macOS, you'll want this enabled
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Zinit Plugins
zinit ice as"command" from"gh-r" \
          atclone"./starship init zsh > init.zsh; ./starship completions zsh > _starship" \
          atpull"%atclone" src"init.zsh"
zinit light starship/starship

zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab
zinit light asdf-vm/asdf

# Add in snippets
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx
zinit snippet OMZP::command-not-found

autoload -Uz compinit && compinit

zinit cdreplay -q

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# Aliases

alias g="git"
alias ls="ls --color"
alias c="clear"
alias vim="nvim"
alias ..="cd .."
alias mux="tmuxinator"

# Shell integrations
eval "$(fzf --zsh)"

# Only use zoxide if available and not in Claude Code
if command -v zoxide &>/dev/null && [[ "$CLAUDECODE" != "1" ]]; then
  # Unalias zi if set by zinit, to avoid conflict with zoxide's zi function
  (( ${+aliases[zi]} )) && unalias zi
  eval "$(zoxide init zsh)"
  # Override _z_cd to use builtin cd, so alias cd="z" doesn't cause recursion
  _z_cd() { builtin cd "$@" || return "$?"; [ "$_ZO_ECHO" = "1" ] && echo "$PWD"; }
  alias cd="z"
fi

if [ -e ~/.zshrc.local ]; then
  # Put local machine overrides here.
  source ~/.zshrc.local
fi

export PATH="$HOME/.local/bin:$PATH"

# bun completions
[ -s "/Users/hugoribeira/.bun/_bun" ] && source "/Users/hugoribeira/.bun/_bun"

# Go binaries (go install)
export PATH="$PATH:$HOME/go/bin"
