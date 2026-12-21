#!/usr/bin/env bash
# 50-vm-guest.sh - guest integration based on the hypervisor

set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "50 - Guest tools (hypervisor detection)"


# Writes the session wrapper

set_session_wrapper() {
  install -Dm755 /dev/stdin /usr/local/bin/arkry-session-bspwm <<WRAP
#!/bin/sh
# Arkry: guest integration + bspwm startup (used by the ly session)
$1
exec bspwm
WRAP
  if [ -f /usr/share/xsessions/bspwm.desktop ]; then
    sed -i 's|^Exec=.*|Exec=/usr/local/bin/arkry-session-bspwm|' /usr/share/xsessions/bspwm.desktop
  fi
  info "'bspwm' session -> /usr/local/bin/arkry-session-bspwm"
}

setup_virtualbox() {
  log "VirtualBox: virtualbox-guest-utils"
  pac_install virtualbox-guest-utils
  systemctl enable --now vboxservice.service

  # shared folders --> vboxsf group
  if id -nG "$ARKRY_USER" | grep -qw vboxsf; then
    ok "user already in the vboxsf group"
  else
    gpasswd -a "$ARKRY_USER" vboxsf; info "user added to vboxsf (re-login to take effect)"
  fi

  # /media PERMANENTLY accessible (vboxservice auto-mounts it as 700 root)
  chmod 0755 /media 2>/dev/null || true
  install -Dm644 /dev/stdin /etc/tmpfiles.d/arkry-media.conf <<'TMP'
# Arkry: keep /media traversable so the shared folders (770 vboxsf) stay
# accessible to the user after every boot.
d /media 0755 root root -
TMP
  ok "/media persistent (0755 via tmpfiles)"

  # clipboard runs from bspwmrc (guarded by vboxservice); make ly launch bspwm directly
  [ -f /usr/share/xsessions/bspwm.desktop ] && sed -i 's|^Exec=.*|Exec=bspwm|' /usr/share/xsessions/bspwm.desktop
  disable_ipv6_vbox
  ok "VirtualBox guest ready (vboxservice + vboxsf; clipboard via bspwmrc)"
}

setup_vmware() {
  log "VMware: open-vm-tools"
  pac_install open-vm-tools
  systemctl enable --now vmtoolsd.service
  systemctl enable --now vmware-vmblock-fuse.service 2>/dev/null || true
  set_session_wrapper 'command -v vmware-user-suid-wrapper >/dev/null 2>&1 && vmware-user-suid-wrapper >/dev/null 2>&1 || true'
  ok "VMware guest ready (open-vm-tools + vmtoolsd)"
}

VIRT="$(systemd-detect-virt 2>/dev/null || echo none)"
info "Detected hypervisor: $VIRT"
case "$VIRT" in
  oracle) setup_virtualbox ;;
  vmware) setup_vmware ;;
  *) warn "Hypervisor '$VIRT' not managed (supported: virtualbox/oracle, vmware). Nothing to do."; exit 0 ;;
esac

warn "Log out of bspwm (super+shift+q) and log back in through ly, or reboot, so the clipboard/resize and the persistent /media take effect."
