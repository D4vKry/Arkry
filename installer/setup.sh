#!/usr/bin/env bash

set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # .../installer
source "$HERE/lib/common.sh"

# --list without root
if [ "${1:-}" = "--list" ]; then
  section "Available modules"
  find "$HERE/modules" -maxdepth 1 -name '[0-9]*.sh' | sort | while read -r m; do echo "  $(basename "$m")"; done
  exit 0
fi

require_root
section "Arkry - setup (Phase 2)"
info "target user: $ARKRY_USER"

# On VirtualBox, turn off IPv6 BEFORE downloading anything (NAT doesn't route it)
disable_ipv6_vbox

mapfile -t all < <(find "$HERE/modules" -maxdepth 1 -name '[0-9]*.sh' | sort)
[ "${#all[@]}" -gt 0 ] || die "no modules in $HERE/modules"

# filter by prefix if arguments are passed
mods=("${all[@]}")
if [ "$#" -gt 0 ]; then
  mods=()
  for m in "${all[@]}"; do
    b="$(basename "$m")"
    for a in "$@"; do [[ "$b" == "$a"* ]] && { mods+=("$m"); break; }; done
  done
  [ "${#mods[@]}" -gt 0 ] || die "no module matches: $*"
fi

info "will run: $(printf '%s ' "${mods[@]##*/}")"
for m in "${mods[@]}"; do
  bash "$m" || die "failed at $(basename "$m"). Fix it and re-run (it's idempotent)."
done

section "setup complete"
ok "modules: $(printf '%s ' "${mods[@]##*/}")"
