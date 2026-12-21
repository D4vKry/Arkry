#!/usr/bin/env bash

[ -n "${_ARKRY_COMMON_LOADED:-}" ] && return 0
_ARKRY_COMMON_LOADED=1

# repo paths

_ARKRY_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARKRY_INSTALLER_DIR="$(dirname "$_ARKRY_LIB_DIR")"
ARKRY_REPO_DIR="$(dirname "$ARKRY_INSTALLER_DIR")"
ARKRY_PKG_DIR="$ARKRY_INSTALLER_DIR/packages"
ARKRY_MODULES_DIR="$ARKRY_INSTALLER_DIR/modules"


# target user for AUR

ARKRY_USER="${SUDO_USER:-${ARKRY_USER:-$(id -un)}}"
ARKRY_HOME="$(getent passwd "$ARKRY_USER" | cut -d: -f6)"
ARKRY_HOME="${ARKRY_HOME:-$HOME}"


# logging

if [ -t 1 ]; then
  _cg=$'\033[1;32m'; _cy=$'\033[1;33m'; _cr=$'\033[1;31m'; _cb=$'\033[1;34m'; _c0=$'\033[0m'
else
  _cg=""; _cy=""; _cr=""; _cb=""; _c0=""
fi
log()     { printf '%s[*]%s %s\n' "$_cg" "$_c0" "$*"; }
info()    { printf '%s[>]%s %s\n' "$_cb" "$_c0" "$*"; }
ok()      { printf '%s[+]%s %s\n' "$_cg" "$_c0" "$*"; }
warn()    { printf '%s[!]%s %s\n' "$_cy" "$_c0" "$*" >&2; }
err()     { printf '%s[x]%s %s\n' "$_cr" "$_c0" "$*" >&2; }
die()     { err "$*"; exit 1; }
section() { printf '\n%s==>%s %s\n' "$_cb" "$_c0" "$*"; }



# utilities

have()         { command -v "$1" >/dev/null 2>&1; }
require_root() { [ "$(id -u)" -eq 0 ] || die "Root required. Run with sudo."; }
require_user() { [ "$(id -u)" -ne 0 ] || die "Don't run this as root (makepkg/AUR)."; }
as_user()      { sudo -u "$ARKRY_USER" -H "$@"; }   

confirm() { local a; read -rp "$* [y/N] " a; [[ "$a" =~ ^[yYsS]$ ]]; }

backup_file() {  
  local f="$1"
  if [ -f "$f" ] && [ ! -f "$f.arkry.bak" ]; then
    cp -a "$f" "$f.arkry.bak"; info "backup: $f.arkry.bak"
  fi
  return 0
}


#  pacman
pacman_conf="/etc/pacman.conf"
pkg_installed()   { pacman -Qq "$1" >/dev/null 2>&1; }
pacman_has_repo() { grep -q "^\[$1\]" "$pacman_conf"; }

pac_install() {  # idempotent, --needed
  [ "$#" -gt 0 ] || return 0
  pacman -S --needed --noconfirm "$@"
}

pac_install_list() { 
  local list="$1"
  [ -f "$list" ] || die "list not found: $list"
  local pkgs; mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$list" | awk '{print $1}')
  [ "${#pkgs[@]}" -gt 0 ] || { warn "empty list: $list"; return 0; }
  info "Installing ${#pkgs[@]} packages from $(basename "$list")"
  pac_install "${pkgs[@]}"
}

# disable ipv6 to avoid internet problems 

disable_ipv6_vbox() {
  [ "$(systemd-detect-virt 2>/dev/null)" = oracle ] || return 0
  have nmcli || return 0
  local c
  while IFS= read -r c; do
    [ -n "$c" ] && nmcli connection modify "$c" ipv6.method disabled 2>/dev/null || true
  done < <(nmcli -t -f NAME connection show 2>/dev/null)
  systemctl restart NetworkManager 2>/dev/null || true
  sleep 2
  if ! getent hosts archlinux.org >/dev/null 2>&1; then
    while IFS= read -r c; do
      [ -n "$c" ] && nmcli connection modify "$c" ipv4.dns "1.1.1.1 8.8.8.8" ipv4.ignore-auto-dns yes 2>/dev/null || true
    done < <(nmcli -t -f NAME connection show 2>/dev/null)
    systemctl restart NetworkManager 2>/dev/null || true
    sleep 2
  fi
  info "IPv6 disabled + IPv4 DNS forced if needed (VirtualBox NAT)"
}
