#!/usr/bin/env bash
# 00-repos.sh --> enables multilib, Chaotic-AUR and blackarch
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "00 - Repositories (multilib, Chaotic-AUR, BlackArch)"

have pacman || die "pacman not found"
have curl   || pac_install curl
ping -c1 -W3 archlinux.org >/dev/null 2>&1 || warn "No apparent connectivity; downloads may fail."

if [ ! -d /etc/pacman.d/gnupg ]; then
  log "Initializing pacman keyring"
  pacman-key --init
  pacman-key --populate archlinux
fi

harden_dirmngr() {
  local conf=/etc/pacman.d/gnupg/dirmngr.conf
  grep -q '^disable-ipv6'      "$conf" 2>/dev/null || echo 'disable-ipv6'      >> "$conf"
  grep -q '^standard-resolver' "$conf" 2>/dev/null || echo 'standard-resolver' >> "$conf"
  gpgconf --homedir /etc/pacman.d/gnupg --kill dirmngr >/dev/null 2>&1 || pkill -x dirmngr 2>/dev/null || true
  info "dirmngr: IPv6 disabled (VirtualBox NAT fix)"
}
harden_dirmngr

backup_file "$pacman_conf"


grep -q '^Color'             "$pacman_conf" || sed -i 's/^#\s*Color/Color/'                              "$pacman_conf"
grep -q '^Color'             "$pacman_conf" || sed -i '/^\[options\]/a Color'                             "$pacman_conf"
grep -q '^ParallelDownloads' "$pacman_conf" || sed -i 's/^#\s*ParallelDownloads.*/ParallelDownloads = 5/' "$pacman_conf"
grep -q '^ParallelDownloads' "$pacman_conf" || sed -i '/^\[options\]/a ParallelDownloads = 5'            "$pacman_conf"

# multilib
if pacman_has_repo multilib; then
  ok "multilib already enabled"
else
  log "Enabling multilib"
  sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' "$pacman_conf"
  pacman_has_repo multilib || die "couldn't enable multilib"
fi

recv_key_multi() {  
  local key="$1" s
  local servers=(keyserver.ubuntu.com hkp://keyserver.ubuntu.com:80 pgp.mit.edu keys.openpgp.org)
  for s in "${servers[@]}"; do
    info "key ${key:(-8)} from $s"
    pacman-key --recv-keys "$key" --keyserver "$s" 2>/dev/null && { pacman-key --lsign-key "$key"; return 0; }
    warn "keyserver $s failed, trying another..."
  done
  return 1
}

# Chaotic-AUR
setup_chaotic() {
  pacman_has_repo chaotic-aur && { ok "Chaotic-AUR already configured"; return 0; }
  log "Configuring Chaotic-AUR"
  recv_key_multi 3056513887B78AEB || { warn "no Chaotic key; SKIPPING Chaotic."; return 1; }
  pacman -U --noconfirm \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' \
    || { warn "failed installing Chaotic keyring/mirrorlist; skipping."; return 1; }
  pacman_has_repo chaotic-aur || cat >> "$pacman_conf" <<'CONF'

[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist
CONF
  ok "Chaotic-AUR added"
}
setup_chaotic || warn "Chaotic-AUR not configured (retryable)."


# BlackArch

setup_blackarch() {
  pacman_has_repo blackarch && { ok "BlackArch already configured"; return 0; }
  log "Configuring BlackArch (manual)"
  recv_key_multi F9A6E68A711354D84A9B91637533BAFE69A25079 \
    || die "Couldn't fetch the BlackArch key from any keyserver."
  sed -i '/^\[blackarch\]/,$d' "$pacman_conf"
  cat >> "$pacman_conf" <<'CONF'
[blackarch]
Server = https://ftp.halifax.rwth-aachen.de/blackarch/$repo/os/$arch
Server = https://mirror.dogado.de/blackarch/$repo/os/$arch
Server = https://mirrors.hust.edu.cn/blackarch/$repo/os/$arch
CONF
  pacman -Sy
  pac_install blackarch-keyring blackarch-mirrorlist
  sed -i '/^\[blackarch\]/,$d' "$pacman_conf"
  cat >> "$pacman_conf" <<'CONF'
[blackarch]
Include = /etc/pacman.d/blackarch-mirrorlist
CONF
  ok "BlackArch added (official keyring+mirrorlist)"
}
setup_blackarch

log "Syncing databases (pacman -Syy)"
pacman -Syy
ok "Active repos: $(grep -oE '^\[(multilib|chaotic-aur|blackarch)\]' "$pacman_conf" | tr -d '[]' | paste -sd', ')"
