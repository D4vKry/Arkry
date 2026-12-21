#!/usr/bin/env bash
# 40-dotfiles.sh - deploys the real dotfiles (theme + settarget + wallpaper + kitty)

set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "40 - Dotfiles (hack theme + target widget + wallpaper + kitty)"

DOT="$ARKRY_REPO_DIR/dotfiles"
[ -d "$DOT" ] || die "can't find dotfiles/ in $ARKRY_REPO_DIR"


# widget commands

install -Dm755 "$DOT/bin/settarget"   /usr/local/bin/settarget
install -Dm755 "$DOT/bin/cleartarget" /usr/local/bin/cleartarget
ok "settarget / cleartarget in /usr/local/bin"

deploy_configs() {  
  local H="$1" owner="${2:-}"
  install -d "$H/.config/bspwm" "$H/.config/sxhkd" "$H/.config/picom" \
             "$H/.config/polybar" "$H/.config/kitty" "$H/.config/Wallpapers" \
             "$H/captures" "$H/.cache/arkry"
  [ -f "$H/.config/bspwm/bspwmrc" ] && cp -n "$H/.config/bspwm/bspwmrc" "$H/.config/bspwm/bspwmrc.pre-arkry" || true
  [ -f "$H/.config/sxhkd/sxhkdrc" ] && cp -n "$H/.config/sxhkd/sxhkdrc" "$H/.config/sxhkd/sxhkdrc.pre-arkry" || true
  install -Dm755 "$DOT/bspwm/bspwmrc"     "$H/.config/bspwm/bspwmrc"
  install -Dm644 "$DOT/sxhkd/sxhkdrc"     "$H/.config/sxhkd/sxhkdrc"
  install -Dm755 "$DOT/bspwm/scripts/bspwm_resize" "$H/.config/bspwm/scripts/bspwm_resize"
  install -Dm644 "$DOT/picom/picom.conf"  "$H/.config/picom/picom.conf"
  install -Dm644 "$DOT/kitty/kitty.conf"  "$H/.config/kitty/kitty.conf"
  install -Dm644 "$DOT/kitty/color.ini"   "$H/.config/kitty/color.ini"
  rm -rf "$H/.config/polybar/hack"
  cp -a "$DOT/polybar/hack" "$H/.config/polybar/hack"
  chmod +x "$H/.config/polybar/hack/scripts/"* 2>/dev/null || true   
  install -Dm644 "$DOT/wallpapers/arkry-wall.jpg" "$H/.config/Wallpapers/arkry-wall.jpg"
  [ -n "$owner" ] && chown -R "$owner:$owner" \
    "$H/.config" "$H/.cache" "$H/captures" || true
}

deploy_configs "$ARKRY_HOME" "$ARKRY_USER"
deploy_configs /etc/skel ""
ok "Dotfiles deployed (user + /etc/skel)"

warn "To see it: super+shift+r (restart bspwm) or log out/in through ly."
info "Target:  settarget 10.10.10.5  |  super+i (rofi)  |  cleartarget / super+shift+i"
