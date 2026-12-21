#!/bin/sh
# prints the target IP set with settarget (or a dash if none)
f="$HOME/.cache/arkry/target"
if [ -s "$f" ]; then cat "$f"; else printf -- '-'; fi
