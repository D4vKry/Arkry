# Tools outside pacman

Source and install method for everything that does NOT come from the repos
(extra/blackarch/AUR). Check first whether it already exists in blackarch with
`pacman -Ss <tool>` so you don't clone more than needed.

## Git / manual clones (to /opt)
- **penelope** (shell handler) — `github.com/brightio/penelope`
  - Clone into `/opt/penelope` + its own venv; wrapper in `/usr/bin/penelope`.
  - Idempotent: if `/opt/penelope/.git` exists, `git pull`; otherwise clone.
- **peass-ng** (linPEAS / winPEAS) — `github.com/peass-ng/PEASS-ng`
  - Prefer the latest release binaries (linpeas.sh, winPEAS*) to `/opt/peass/`
    or to `resources/`. Check first whether blackarch ships `peass-ng`.

## Python (pipx)
- **maigret** — `pipx install maigret` (already installed this way on the current VM).
- **bloodyAD** — `pipx install bloodyAD` (or blackarch `bloodyad`; confirm).

## Windows binaries (payloads, NOT installed on the host)
They go to `resources/windows/`, get uploaded to the target, not to pacman:
- **mimikatz.exe** — release from `gentilkiwi/mimikatz` (x64).
- **LaZagne.exe** — release from `AlessandroZ/LaZagne`.

## Exact source still to resolve
Paste the `pacman -Si` output from the resolver to pin extra vs blackarch vs AUR
for: ffuf, netdiscover, ike-scan, dnsenum, enum4linux-ng, subfinder, sublist3r,
responder, pcredz, chisel, legba, bloodyad, gophish, mimikatz, sqsh, peass-ng.
