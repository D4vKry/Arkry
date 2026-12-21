#!/usr/bin/env bash
# resolver-source.sh - tells which repo each tool comes from (run AFTER 00-repos).
# Writes the result to resolver.txt next to the script.
set -uo pipefail
OUT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/resolver.txt"
pkgs=(nmap gobuster ffuf netdiscover ike-scan dnsenum enum4linux-ng subfinder
  sublist3r hydra john hashcat impacket wireshark-cli tcpdump wifite netexec
  crackmapexec responder pcredz chisel legba bloodyad gophish mimikatz sqsh
  peass-ng wpscan sqlmap metasploit ghidra)
: > "$OUT"
for p in "${pkgs[@]}"; do
  r=$(pacman -Si "$p" 2>/dev/null | awk -F': +' '/^Repository/{print $2; exit}')
  printf '%-16s %s\n' "$p" "${r:-AUR/pip/manual}" | tee -a "$OUT"
done
echo "-> $OUT"
