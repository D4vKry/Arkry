#!/usr/bin/env bash
# 30-tools.sh - installs all the tools

set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "30 - Tools (repos + AUR)"

pacman_has_repo blackarch || die "missing the blackarch repo; run 00-repos.sh first"


# AUR Helper

if ! have yay; then
  log "Installing AUR helper (yay)"
  pac_install yay || die "couldn't install yay (make sure chaotic-aur is active)"
fi

# repo tools
for f in tools-recon tools-web tools-ad tools-passwords tools-post tools-osint tools-reversing wordlists; do
  list="$ARKRY_PKG_DIR/$f.txt"
  [ -f "$list" ] && pac_install_list "$list" || info "no $f.txt list (skipping)"
done


# AUR packages via yay as user

AUR_LIST="$ARKRY_PKG_DIR/aur.txt"
if [ -f "$AUR_LIST" ]; then
  mapfile -t aur_pkgs < <(grep -vE '^\s*(#|$)' "$AUR_LIST" | awk '{print $1}')
  if [ "${#aur_pkgs[@]}" -gt 0 ]; then
    pac_install base-devel git   # needed to build from AUR
    info "AUR (${#aur_pkgs[@]}): ${aur_pkgs[*]}"
    warn "yay builds as '$ARKRY_USER' and will ask for THEIR sudo password to install."
    as_user yay -S --needed --noconfirm --answerdiff None --answeredit None --answerclean None "${aur_pkgs[@]}" \
      || warn "some AUR package failed; retry by hand: yay -S <pkg>"
  fi
fi

ok "Tools installed."
info "Handled separately (notes/outside-pacman.md): penelope and peass (git/opt clone),"
info "maigret (pipx) and Windows payloads (lazagne.exe); mimikatz (blackarch) already ships its .exe."
