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

## HSML edition (Linux)
Each mod has its own runtime root (`infinite-magic/hsml/native/runtime/` builds `-Only infmagic`, `full-magic-radiance/hsml/native/runtime/` builds `-Only radiance`).
Requirements: PowerShell 7 (the build script is `pwsh`, not Windows PowerShell), gcc with libc headers, Python 3.10+ (`python3`),
binutils (`objdump`), and the ICU library PowerShell needs (`libicu`). Debian/Ubuntu (Ubuntu 22.04 shown): `sudo apt install gcc libc6-dev python3 binutils libicu70 curl`
(the ICU package name carries the release number, e.g. `libicu74` on Ubuntu 24.04); Fedora: `sudo dnf install gcc glibc-devel python3 binutils libicu curl`.
Installing PowerShell 7 itself needs no root: this fetches Microsoft's prebuilt 7.7.0 tarball into your home folder and checks its SHA-256
(the same file and checksum CI uses; distro packages of PowerShell 7 work too, see Microsoft's install guide for `powershell`).
```
curl -fsSL -o /tmp/pwsh.tar.gz https://github.com/PowerShell/PowerShell/releases/download/v7.7.0/powershell-7.7.0-linux-x64.tar.gz
echo "c89d9c682d2c403dfe726f3df948e359675235a5bd6fab535776de69729ca0cb  /tmp/pwsh.tar.gz" | sha256sum -c -
mkdir -p ~/pwsh && tar -xzf /tmp/pwsh.tar.gz -C ~/pwsh && chmod +x ~/pwsh/pwsh
~/pwsh/pwsh -NoProfile -File infinite-magic/hsml/native/runtime/build.ps1 -Only infmagic -Release
~/pwsh/pwsh -NoProfile -File full-magic-radiance/hsml/native/runtime/build.ps1 -Only radiance -Release
```
Run the last lines from the repository root. The `.so` files land in `<root>/hsml/native/runtime/out/<id>/standard/` (`InfiniteMagic.so`, `FullMagicRadiance.so`).
Without `-Target` the script builds for the host, so on Linux it builds the `.so` with gcc.
`-Release` makes a `.so` that needs a glibc newer than 2.35 fail the build (without it, a warning), so the file loads on
current distributions. Build on Ubuntu 22.04 or another system with glibc 2.35 or older if you want a binary you can share.
Each root's `tests/run_load_test.ps1` loads its `.so` the way HSML does and checks its hook (needs gcc).

The runtime shares a small block of memory between the suite's mods through `/dev/shm/HyruleHUDSuite-runtime-<pid>`. At start
it removes such segments only when their process no longer exists, checked with `kill(pid, 0)`. A game run inside a container
that shares `/dev/shm` with the host, under a different pid namespace, could therefore see a live segment as stale. That setup
isn't expected.

To build the Windows DLLs from Linux, add `-Target windows` and point `-LlvmMingw` (or `HHS_LLVM_MINGW`) at a Linux llvm-mingw
(the ucrt x86_64 build for your host, from https://github.com/mstorsjo/llvm-mingw/releases; it contains
`bin/x86_64-w64-mingw32-clang`):
```
~/pwsh/pwsh -NoProfile -File infinite-magic/hsml/native/runtime/build.ps1 -Only infmagic -Target windows -LlvmMingw <llvm-mingw folder>
```
`tools/make-package.ps1 -Template infmagic` (and `-Template radiance`, from its own root) then packs every binary present (DLL, `.so`, or both) into the
package ZIP and the separate Source ZIP in that root's `dist/`. CI (`.github/workflows/build.yml`) does all of this on every push and publishes the ZIPs on a tag.
