# Infinite Magic v1.0 (Lichii) — Source and build notes

## Source identity
The shipped `exefs/subsdk3` is **not** the original working module. Codex created
this new, fully sourced replacement in `lichii-sourced-replacement-01` on 2026-11-21.
The original Lichii module source was not recovered. Its previous compiled module
must not be distributed under a false claim that this new source generated it.

- Replacement compiled module SHA-256: `d552b04aec0494396124d8130ec3d0fcbc3cba66f2fea8cf55d9e15b8fbd0f46`
- Historical working compiled module SHA-256: `820b4b904b45b760ed852bfb0e793086d84f53bf65e44a72ab709c704d1ab05a` (not bundled)
- IPS SHA-256: `9035592ca3735ce5c9e1dfee293f5952e4fd19510a84033567dd4367dfaf8d5b` (matches historical working IPS byte-for-byte)
- Embedded build manifest: `SOURCE/build-manifest.json`
- Archived validation summary: `SOURCE/validation.json`

## Regenerate from source
Requires Python 3 and AArch64-capable Clang/LLD. Codex built the bundled module
using **Clang 23.1.5 / LLD 23.1.5** from its local LLVM toolchain; the exact original
build commands and local absolute toolchain paths are preserved in `SOURCE/build-manifest.json`.

From `SOURCE/`:

```sh
python build.py --clang /path/to/clang --lld /path/to/ld.lld --out ./rebuilt
```

Outputs `rebuilt/exefs/subsdk3`, `rebuilt/exefs/E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.ips` and a build manifest.
Local verification with LLVM 17 successfully rebuilt from these sources and
reproduced the IPS exactly; the module's SHA differed from the shipped LLVM 23
binary because different compiler versions can generate different machine code.
This is a source compilation check, **not an emulated game or real gameplay test**.

`SOURCE/test_module.py` uses the third-party Python `unicorn` ARM64 emulator for
modeled game API checks; it is optional for compilation. Its recorded 41 cases
and call-parity test are in `SOURCE/validation.json`. These tests were run in
Codex's development environment, not rerun in this sandbox where Unicorn was
not installed. Game code and proprietary game assets are not bundled.

## License and authorship
New source comments identify substantive adaptation of the GPL-3.0-licensed
magic refill implementation and module approach of **Wayfarer** by
**MelianLuthien**: https://github.com/MelianLuthien/Wayfarer.
PixelSage directed the standalone mod and gameplay requirements; implementation
and adaptation were performed with OpenAI Codex assistance. The derived
implementation is distributed under **GNU GPL v3 only**. Consult LICENSE and
THIRD_PARTY_NOTICES.md. This does not imply upstream developer endorsement.

## Gameplay acceptance
**PENDING.** Validate the new binary in Lichii before uploading to GameBanana.
A successful earlier build or earlier in-game test is not a pass for this new one.
