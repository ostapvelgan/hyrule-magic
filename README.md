# Hyrule Magic — Infinite Magic + Full Magic Radiance

## Community development

**Open Source — Community Ports Welcome — Reduced Active Maintenance**

These are the existing PixelSage releases, preserved for the community; this publication is not a new gameplay update.
The currently published Lichii and Longshot packages are our final actively maintained release line for now.
Community forks, modifications, improvements and recompilation ports are welcome under each file's applicable source license.
Keep copyright, license and third-party notices intact. Credit and links to PixelSage are appreciated, not extra license conditions.
Unofficial ports are maintained independently by their authors. PixelSage does not commit to future recompilation or HSML
compatibility, regular pull-request review, or ongoing support for upstream updates.

> **Released.** Downloads: https://gamebanana.com/mods/743877 · Source · Licenses: **GPL-3.0-only** (Infinite Magic), **GPL-3.0-or-later** (Full Magic Radiance).

- **Infinite Magic** keeps the magic meter full. It adapts the MAGIC implementation of *Wayfarer* by **MelianLuthien** (GPL-3.0-only).
- **Full Magic Radiance** makes the magic meter glow while it is full. Independently developed, released under GPL-3.0-or-later.

## License
**GPL-3.0-only** (Infinite Magic, adapts Wayfarer by MelianLuthien) and **GPL-3.0-or-later** (Full Magic Radiance). `COPYING`, `NOTICE.md`.
Credit: please mention "Based on … by PixelSage" and link the GameBanana page and this repository (a request, not a license condition — see `CONTRIBUTING.md`).

## Building at a glance
| Need | Version used for the published files | Notes |
|---|---|---|
| Python | 3.13 (3.10+ works) | `pip install keystone-engine==0.9.2 unicorn zstandard Pillow` (install these Python dependencies yourself) |
| llvm-mingw (clang + LLD) | 23.1.5 (the one Longshot 3.0.0's launcher installs) | other versions build working but not byte-identical binaries |
| Windows PowerShell or PowerShell 7 | 5.1 / 7 (7 required on Linux) | HSML build scripts |
| HSML | 1.3.0 / 2.0.0 (Windows); 2.1+ (Linux) | only to *run* the HSML edition (https://gamebanana.com/mods/741559) |

**Game-derived inputs you must provide yourself (never included, never commit them):** from your own legally obtained dump of
*The Legend of Zelda: Ocarina of Time* (Switch 2, title 0400486024DEC000, update v131072, main Build ID E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348):
- `text.bin` — the decompressed `.text` segment of `main` (Full Magic Radiance Lichii IPS)
- (Infinite Magic Lichii and both HSML DLLs: no game input)
Put them in one folder and point `HHS_ANALYSIS` at it. The builders verify the `.text` fingerprint and every hooked instruction and refuse anything else.

```powershell
$env:HHS_ANALYSIS   = "<folder with your game-derived inputs>"
$env:HHS_LLVM_MINGW = "<llvm-mingw root>"          # optional if Longshot's launcher installed one
python tools/check_env.py                          # checks everything below
python full-magic-radiance\lichii\SOURCE\build_radiance_lichii.py --main-text $env:HHS_ANALYSIS\text.bin --output build\radiance.ips
python infinite-magic\lichii\SOURCE\build.py --clang $env:HHS_LLVM_MINGW\bin\clang.exe --lld $env:HHS_LLVM_MINGW\bin\ld.lld.exe --out build\im
cd infinite-magic\hsml;      powershell -ExecutionPolicy Bypass -File native\runtime\build.ps1 -Only infmagic   # -> native\runtime\out
cd ..\..\full-magic-radiance\hsml; powershell -ExecutionPolicy Bypass -File native\runtime\build.ps1 -Only radiance
```
Linux: both HSML mods also build as native `.so` files (`build.ps1 -Release` under PowerShell 7, load-tested in CI) for Triforce through HSML's native Linux loader; version 1.1, not yet published (see `INSTALL.md`, `BUILDING.md`). Full Magic Radiance's `.so` hooks `f_802f2b70` directly on Linux (see `full-magic-radiance/TECHNICAL.md`).
Expected results and which published file each build reproduces byte-for-byte: `docs/SOURCE_STATUS.md`. Full details: `BUILDING.md`.

| Folder | Content |
|---|---|
| `infinite-magic/hsml/`, `full-magic-radiance/hsml/` | the released corresponding-source archives of the HSML v1.0 DLLs, unpacked (build scripts sanitized, see `docs/SOURCE_STATUS.md`) |
| `infinite-magic/lichii/`, `full-magic-radiance/lichii/` | the source, notices and build notes shipped *inside* the published Lichii ZIPs (binaries removed) |
| `*/legacy-native/` | retired native rebuild packages (source-only), historical |
| `COPYING` | GNU GPL v3 |

Platforms: existing Lichii and Longshot (HSML) releases; reduced active maintenance; Hookshot played during development; others: community ports under the GPL.
See `BUILDING.md`, `INSTALL.md`, `RELEASES.md`, `KNOWN_ISSUES.md`, `CREDITS.md`, `CONTRIBUTING.md`, `docs/`.
