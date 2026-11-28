# Building the magic mods
## HSML editions
Each `*/hsml/` folder is the released *Source* archive: follow its own `BUILDING`/README. Toolchain discovery is configurable:
| Variable | Used by | Meaning |
|---|---|---|
| `HHS_LLVM_MINGW` | HSML build | llvm-mingw root (contains `bin\x86_64-w64-mingw32-clang.exe`). Default: newest under `%LOCALAPPDATA%\LongshotLauncher\toolchains` |
| `HHS_PYTHON` | HSML build | Python for the site generator. Default: `py -3` |
| `HHS_PORT_EXES`, `HHS_MANAGER_APP` | `verify_port_symbols.ps1` only | Port exes to check, and the archived Manager PE reader it needs |
Known: the DLLs rebuild byte-identically once two empty `zstd` folders the archive omits are created (Manager v1.3 QA finding).
## Lichii editions
- Full Magic Radiance: `full-magic-radiance/lichii/SOURCE/build_radiance_lichii.py` reproduces the published IPS.
- Infinite Magic: `infinite-magic/lichii/SOURCE/` (`build.py`, `src/infinite_magic.c`, `module.S`, `link.ld`); see `BUILD_AND_SOURCE.md` there.
Exact results: `docs/SOURCE_STATUS.md`.
