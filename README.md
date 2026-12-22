# Arkry

An Arch Linux-based pentesting setup, built as a reproducible installer instead of a prebuilt ISO. You install Arch the way you like it, run one script, and end up with a ready bspwm desktop plus the usual offensive-security toolset.

<img width="1920" height="1076" alt="image" src="https://github.com/user-attachments/assets/2e902119-eca3-40da-8db1-b5f2e1c0723d" />

Made for CTFs, Hack The Box and other authorized, controlled environments. Use it only on systems you own or have explicit permission to test.

## Full guide

You can follow this full instalation --> https://d4vkry.github.io/guias/arkry/ 

## How it works

Two phases:

- **Phase 1 — base system:** done with the official `archinstall` (minimal profile, just add `git`). This handles disk, locale, keymap, timezone, user and bootloader however you want them.
- **Phase 2 — Arkry:** `installer/setup.sh` runs numbered modules that enable the repos (multilib, Chaotic-AUR, BlackArch), install the desktop (bspwm + polybar + ly), the shell (zsh + oh-my-zsh), the tools, and deploy the dotfiles.

The full write-up on how everything fits together lives on my blog. This repo is just the files.

## Install

From a fresh Arch install (after `archinstall` + reboot):

```sh
git clone https://github.com/D4vKry/arkry.git
cd arkry
sudo bash installer/setup.sh
reboot
```

Log in through `ly` and pick the `bspwm` session. That's it.

Re-running `setup.sh` is safe — the modules are idempotent. You can also run a subset by prefix, e.g. `sudo bash installer/setup.sh 30` for just the tools.

## Layout

```
installer/
  setup.sh            Phase 2 orchestrator
  lib/common.sh       shared helpers
  modules/            00-repos → 50-vm-guest
  packages/*.txt      package lists per category
dotfiles/             bspwm, sxhkd, polybar (hack theme), picom, kitty, wallpapers
notes/                install notes / tools outside pacman
```

## Tools

Full lists live in `installer/packages/`. In short:

- **Recon / network:** nmap, tcpdump, wireshark, netdiscover, dnsenum, enum4linux-ng, subfinder, sublist3r, wifite
- **Web:** gobuster, ffuf, dirsearch, nuclei, whatweb, caido, sqlmap, wpscan, git-dumper
- **Active Directory:** netexec, impacket, bloodhound, bloodyAD, evil-winrm, smbmap, responder, mimikatz
- **Passwords:** hydra, john, hashcat, hashid, legba
- **Exploitation / post:** metasploit, chisel, gophish, penelope, peass-ng
- **OSINT / reversing:** sherlock, maigret, ghidra

Also installed: `cleaner`, a disk-cleanup helper for storage-tight VMs ([arch-cleaner](https://github.com/D4vKry/arch-cleaner)).

## Keybindings

Defined in `dotfiles/sxhkd/sxhkdrc`. `Super` is the Windows/Mod4 key.

**Apps & session**

| Shortcut | Action |
|---|---|
| `Super + Return` | Terminal (kitty) |
| `Super + d` | App launcher (rofi) |
| `Super + Shift + f` | Firefox |
| `Super + Shift + b` | Caido |
| `Super + Shift + v` | VS Code (current dir) |
| `Super + Escape` | Reload sxhkd config |
| `Super + Shift + q` | Quit bspwm |
| `Super + Shift + r` | Restart bspwm |

**Windows & layout**

| Shortcut | Action |
|---|---|
| `Super + w` / `Super + Shift + w` | Close / kill window |
| `Super + t` | Tiled |
| `Super + Shift + t` | Pseudo-tiled |
| `Super + s` | Floating |
| `Super + f` | Fullscreen |
| `Super + m` | Toggle monocle/tiled layout |
| `Super + g` | Swap with biggest node |
| `Super + y` | Send marked node to preselected |
| `Super + Ctrl + {m,x,y,z}` | Flag: marked / locked / sticky / private |

**Focus & desktops**

| Shortcut | Action |
|---|---|
| `Super + Arrows` | Focus node by direction |
| `Super + Shift + Arrows` | Move/swap node by direction |
| `Super + {p,b,comma,period}` | Focus parent / brother / first / second |
| `Super + c` / `Super + Shift + c` | Focus next / previous node |
| `Super + [` / `Super + ]` | Focus previous / next desktop |
| `Super + grave` / `Super + Tab` | Focus last node / last desktop |
| `Super + o` / `Super + i` | Focus older / newer in history |
| `Super + {1-9,0}` | Go to desktop |
| `Super + Shift + {1-9,0}` | Send window to desktop |

**Preselect & resize**

| Shortcut | Action |
|---|---|
| `Super + Ctrl + Alt + Arrows` | Preselect direction |
| `Super + Ctrl + {1-9}` | Preselect ratio |
| `Super + Ctrl + space` | Cancel node preselection |
| `Super + Ctrl + Alt + space` | Cancel desktop preselection |
| `Super + Ctrl + Arrows` | Move floating window |
| `Alt + Super + Arrows` | Resize window |

**Arkry**

| Shortcut | Action |
|---|---|
| `Super + Shift + s` | Set target IP (rofi) → shown in polybar |
| `Super + Shift + x` | Clear target IP |

## Credits

- Based on [Arch-AutoBspwm](https://github.com/KrakenEU/Arch-AutoBspwm) by KrakenEU — the original Arch + bspwm setup this started from.
- Polybar **hack** theme by [adi1090x](https://github.com/adi1090x/polybar-themes) (MIT).
- [BlackArch](https://blackarch.org/) and [Chaotic-AUR](https://aur.chaotic.cx/) for the packages.

## License

GPLv3. See `LICENSE`.
