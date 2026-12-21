#!/bin/sh
# prints tun0's IP (HTB/THM VPN) or 'off'
ip=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
[ -n "$ip" ] && printf '%s' "$ip" || printf 'off'
