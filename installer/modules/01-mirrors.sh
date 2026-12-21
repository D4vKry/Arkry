#!/usr/bin/env bash
# 01-mirrors.sh - fast mirrors: reflector + RWTH first on blackarch.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../lib/common.sh"

require_root
section "01 - Mirrors (official reflector + BlackArch EU)"

# official
if have reflector; then
  backup_file /etc/pacman.d/mirrorlist
  log "reflector: ranking official mirrors (ES/FR/DE)"
  reflector --country Spain,France,Germany --protocol https --age 12 --sort rate --latest 10 --download-timeout 3 \
    --save /etc/pacman.d/mirrorlist || warn "reflector failed; keeping the current list"
else
  warn "reflector not installed (should come from base.txt); skipping official"
fi

BA=/etc/pacman.d/blackarch-mirrorlist
if [ -f "$BA" ]; then
  backup_file "$BA"
  sed -i '/rwth-aachen\/blackarch/d' "$BA"   
  sed -i '1i Server = https://ftp.halifax.rwth-aachen.de/blackarch/$repo/os/$arch' "$BA"
  info "BlackArch: RWTH Aachen as the first mirror"
else
  info "no blackarch-mirrorlist yet (run 00-repos first)"
fi

pacman -Syy || warn "sync with warnings"
ok "Mirrors optimized"
