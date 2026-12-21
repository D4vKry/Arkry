#!/usr/bin/env bash
# 10-desktop.sh - desktop: minimal xorg + bspwm stack + ly
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "10 - Desktop (minimal xorg + bspwm + ly)"


# packages

pac_install_list "$ARKRY_PKG_DIR/desktop.txt"



LY_TTY="${LY_TTY:-tty2}"
if pkg_installed ly; then
  systemctl disable "getty@${LY_TTY}.service" >/dev/null 2>&1 && info "getty@${LY_TTY} freed" || true
  if systemctl is-enabled gdm >/dev/null 2>&1; then systemctl disable gdm.service; info "gdm disabled"; fi
  if systemctl enable "ly@${LY_TTY}.service" >/dev/null 2>&1; then
    ok "ly enabled (ly@${LY_TTY}, starts on reboot)"
  else
    warn "Couldn't enable ly@${LY_TTY}.service; check 'pacman -Ql ly | grep service'"
  fi
else
  warn "ly not installed (check desktop.txt)"
fi


# bspwn

xs=/usr/share/xsessions/bspwm.desktop
if [ ! -f "$xs" ]; then
  install -Dm644 /dev/stdin "$xs" <<'DESK'
[Desktop Entry]
Name=bspwm
Comment=Binary space partitioning window manager
Exec=bspwm
Type=Application
DESK
  ok "'bspwm' xsession created"
fi



write_min_config() {   
  local f="$1"
  if [ -e "$f" ]; then info "respecting existing config: $f"; return 1; fi
  install -Dm644 /dev/stdin "$f"
  chown "$ARKRY_USER:$ARKRY_USER" "$f"
  info "minimal config created: $f (placeholder)"
  return 0
}

cfg="$ARKRY_HOME/.config"

if write_min_config "$cfg/bspwm/bspwmrc" <<'BSPWM'
#! /bin/sh
# MINIMAL bspwmrc (Arkry placeholder; replaced in 40-dotfiles)
pgrep -x sxhkd > /dev/null || sxhkd &
bspc monitor -d I II III IV V
bspc config border_width         2
bspc config window_gap          10
bspc config focus_follows_pointer true
BSPWM
then chmod +x "$cfg/bspwm/bspwmrc"; fi

write_min_config "$cfg/sxhkd/sxhkdrc" <<'SXHKD' || true
# MINIMAL sxhkdrc (Arkry placeholder; replaced in 40-dotfiles)
super + Return
	kitty
super + d
	rofi -show run
super + {_,shift + }w
	bspc node -{c,k}
super + shift + r
	bspc wm -r
super + shift + q
	bspc quit
super + {1-5}
	bspc desktop -f '^{1-5}'
SXHKD

chown -R "$ARKRY_USER:$ARKRY_USER" "$cfg/bspwm" "$cfg/sxhkd" 2>/dev/null || true

ok "Desktop installed. Reboot and log in through ly with the 'bspwm' session."
warn "Minimal rescue configs active: replace with the real design in 40-dotfiles."
