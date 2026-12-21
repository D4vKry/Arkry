#!/usr/bin/env bash
# 20-shell.sh - zsh + oh-my-zsh + plugins
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "20 - Shell (zsh + oh-my-zsh + plugins)"

pac_install zsh zsh-autosuggestions zsh-syntax-highlighting git


# ohmyzsh

OMZ_URL="https://github.com/ohmyzsh/ohmyzsh.git"
install_omz() {   # install_omz <dir> <owner|''>
  local d="$1" owner="${2:-}"
  if [ -d "$d/.git" ]; then
    info "oh-my-zsh already present in $d"
  else
    log "cloning oh-my-zsh into $d"
    if [ -n "$owner" ]; then as_user git clone --depth 1 "$OMZ_URL" "$d"
    else git clone --depth 1 "$OMZ_URL" "$d"; fi
  fi
}
install_omz "$ARKRY_HOME/.oh-my-zsh" "$ARKRY_USER"
install_omz "/etc/skel/.oh-my-zsh" ""


# zshrc for ohmyzsh

cat > /etc/skel/.zshrc <<'ZRC'
# Arkry ~/.zshrc (oh-my-zsh)
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git sudo)
source "$ZSH/oh-my-zsh.sh"

# Aliases
command -v lsd >/dev/null && { alias ls='lsd'; alias ll='lsd -lah'; alias la='lsd -a'; }
alias grep='grep --color=auto'
alias ..='cd ..'

# ~/.local/bin on PATH (pipx: maigret, etc.)
export PATH="$HOME/.local/bin:$PATH"

# Arch plugins (syntax-highlighting ALWAYS last)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
ZRC
info "/etc/skel/.zshrc (oh-my-zsh) updated"


USER_ZRC="$ARKRY_HOME/.zshrc"
[ -f "$USER_ZRC" ] && cp -n "$USER_ZRC" "$USER_ZRC.pre-arkry" || true
cp /etc/skel/.zshrc "$USER_ZRC"
chown "$ARKRY_USER:$ARKRY_USER" "$USER_ZRC"
ok "~/.zshrc (oh-my-zsh) deployed"

# default shell -> zsh
CUR_SHELL="$(getent passwd "$ARKRY_USER" | cut -d: -f7)"
case "$CUR_SHELL" in
  */zsh) ok "$ARKRY_USER's shell is already zsh" ;;
  *) chsh -s /usr/bin/zsh "$ARKRY_USER"; ok "$ARKRY_USER's shell -> zsh (effective on next login)" ;;
esac
