# Source status — which source builds which published file

Verified on 2026-11-25 by building this repository's sanitized tree in an isolated temporary copy: Lichii builds with the
owner's own decoded `text.bin`/`PaNumDisplay_00.buil` and Python 3.13 + keystone/unicorn; HSML builds with llvm-mingw
(clang 23.1.5, the version Longshot 3.0.0's launcher installs). Published files = the GameBanana downloads listed in `RELEASES.md`.

| Published file | Source | Build | Result |
|---|---|---|---|
| Lichii `infinite_magic_v10_lichii_.zip` | `infinite-magic/lichii/SOURCE/` (shipped inside the ZIP) | `python SOURCE/build.py --clang <llvm-mingw>/bin/clang.exe --lld <llvm-mingw>/bin/ld.lld.exe` (clang 23.1.5) | `subsdk3` + IPS **byte-identical**; **gameplay of this build is not recorded** |
| Lichii `full_magic_radiance_v10_lichii_.zip` | `full-magic-radiance/lichii/SOURCE/build_radiance_lichii.py` | `--main-text <text.bin> --output <ips>` (keystone) | IPS **byte-identical** |
| HSML `infinite_magic_v10_hsml_.zip` | `infinite-magic/hsml/` (= released Source ZIP) | `native/runtime/build.ps1 -Only infmagic` (writes `native/runtime/out`) | DLL **byte-identical** |
| HSML `full_magic_radiance_v10_hsml_.zip` | `full-magic-radiance/hsml/` (= released Source ZIP) | `native/runtime/build.ps1 -Only radiance` | DLL **byte-identical** |

Byte-identical results depend on the same toolchain versions; other compilers will build working but different binaries.
No gameplay test was run as part of this check.
