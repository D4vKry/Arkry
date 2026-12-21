#!/usr/bin/env bash
# 35-manual-tools.sh - tools outside pacman: penelope, peass-ng, maigret, arch-cleaner via github

set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "35 - Manual tools (/opt + pipx)"

pac_install git python python-pipx curl pacman-contrib


# penelope + path

setup_penelope() {
  local dir=/opt/penelope
  if [ -d "$dir/.git" ]; then
    log "penelope: git pull"
    git -C "$dir" pull --ff-only || warn "git pull penelope failed (continuing)"
  else
    log "penelope: cloning"
    git clone --depth 1 https://github.com/brightio/penelope.git "$dir"
  fi
  [ -d "$dir/venv" ] || python -m venv "$dir/venv"
  [ -f "$dir/requirements.txt" ] && { "$dir/venv/bin/pip" install -q -r "$dir/requirements.txt" || warn "pip penelope failed"; } || true
  install -Dm755 /dev/stdin /usr/local/bin/penelope <<'WRAP'
#!/bin/sh
exec /opt/penelope/venv/bin/python /opt/penelope/penelope.py "$@"
WRAP
  ok "penelope -> /usr/local/bin/penelope"
}

# al important peass-ng

setup_peass() {
  local dir=/opt/peass base="https://github.com/peass-ng/PEASS-ng/releases/latest/download"
  mkdir -p "$dir"
  log "peass-ng: downloading latest release"
  curl -fsSL -o "$dir/linpeas.sh"     "$base/linpeas.sh"     || warn "linpeas.sh failed"
  curl -fsSL -o "$dir/winPEASx64.exe" "$base/winPEASx64.exe" || warn "winPEASx64.exe failed"
  curl -fsSL -o "$dir/winPEASany.exe" "$base/winPEASany.exe" || warn "winPEASany.exe failed"
  chmod +x "$dir/linpeas.sh" 2>/dev/null || true
  [ -f "$dir/linpeas.sh" ] && ln -sf "$dir/linpeas.sh" /usr/local/bin/linpeas
  ok "peass in $dir (linpeas on PATH; winPEAS* are Windows payloads)"
}


# maigret --> pipx (easier)

setup_maigret() {
  if as_user pipx list 2>/dev/null | grep -qi maigret; then
    ok "maigret already installed (pipx)"
  else
    log "maigret: pipx install"
    as_user pipx install maigret || warn "pipx install maigret failed"
  fi
}

# arch-cleaner --> cleaner command

setup_cleaner() {
  local dir=/opt/arch-cleaner
  if [ -d "$dir/.git" ]; then
    log "arch-cleaner: git pull"
    git -C "$dir" pull --ff-only || warn "git pull arch-cleaner failed (continuing)"
  else
    log "arch-cleaner: cloning"
    git clone --depth 1 https://github.com/D4vKry/arch-cleaner.git "$dir"
  fi
  chmod +x "$dir/cleaner.sh" 2>/dev/null || true
  ln -sf "$dir/cleaner.sh" /usr/local/bin/cleaner
  ok "arch-cleaner -> /usr/local/bin/cleaner (run: sudo cleaner)"
}

setup_penelope
setup_peass
setup_maigret
setup_cleaner

ok "Manual tools ready."
info "Remaining Windows payloads (lazagne.exe) -> resources/windows/ (not added yet)."
