#!/usr/bin/env bash
set -euo pipefail

# Run as the user whose shell configuration should be managed.
. /etc/os-release
if [[ "$ID" != ubuntu && "$ID" != debian ]]; then
  echo 'This installer supports Ubuntu and Debian only.' >&2
  exit 1
fi
if ((EUID == 0)); then
  elevate=()
else
  elevate=(sudo)
  command -v sudo >/dev/null || {
    echo 'sudo is required for package installation.' >&2
    exit 1
  }
fi

printf '\n==> Installing packages\n'
"${elevate[@]}" apt-get update
"${elevate[@]}" apt-get install -y \
  vim bash bash-completion zsh zsh-autosuggestions zsh-syntax-highlighting \
  git curl wget tree less man-db manpages nano file unzip ca-certificates \
  procps htop iproute2 iputils-ping dnsutils jq ripgrep fzf shellcheck strace

backup=$(mktemp -d "$HOME/.lab-bootstrap-backup.XXXXXXXX")
mkdir -p "$HOME/.config/linux-lab"
for f in .vimrc .bashrc .zshrc .config/linux-lab/vimrc .config/linux-lab/bashrc .config/linux-lab/zshrc; do
  if [[ -f "$HOME/$f" ]]; then
    mkdir -p "$backup/$(dirname "$f")"
    cp -pL "$HOME/$f" "$backup/$f"
  fi
done

cat >"$HOME/.config/linux-lab/vimrc" <<'VIM'
set nocompatible
set encoding=utf-8
set number relativenumber cursorline showcmd showmatch
syntax on
filetype plugin indent on
set background=dark
colorscheme default
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab
set autoindent smartindent
set ignorecase smartcase incsearch hlsearch
set wildmenu laststatus=2 scrolloff=5 mouse=a
VIM

cat >"$HOME/.config/linux-lab/bashrc" <<'BASH'
[[ $- == *i* ]] || return
HISTSIZE=10000
HISTFILESIZE=10000
HISTCONTROL=ignoreboth
shopt -s histappend checkwinsize
PS1='\[\e[36m\]\h\[\e[0m\] \[\e[34m\]\w\[\e[0m\] \$ '
alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias cls='clear'
alias c='clear'
alias ..='cd ..'
if [[ -r /usr/share/bash-completion/bash_completion ]] && ! declare -F _init_completion >/dev/null; then
    source /usr/share/bash-completion/bash_completion
fi
BASH

cat >"$HOME/.config/linux-lab/zshrc" <<'ZSH'
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS SHARE_HISTORY AUTO_CD
autoload -Uz compinit
compinit
PROMPT='%F{cyan}%m%f %F{blue}%~%f %# '
alias ll='ls -lah --color=auto'
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias cls='clear'
alias c='clear'
alias ..='cd ..'
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH

append_once() {
  local file=$1 line=$2
  touch "$file"
  if ! grep -Fxq -- "$line" "$file"; then
    printf '\n%s\n' "$line" >>"$file"
  fi
}
append_once "$HOME/.vimrc" 'source ~/.config/linux-lab/vimrc'
append_once "$HOME/.bashrc" 'source "$HOME/.config/linux-lab/bashrc"'
append_once "$HOME/.zshrc" 'source "$HOME/.config/linux-lab/zshrc"'

bash -n "$HOME/.config/linux-lab/bashrc"
zsh -n "$HOME/.config/linux-lab/zshrc"
printf '\nSetup complete. Backups: %s\nStart a new shell with bash or zsh.\n' "$backup"
