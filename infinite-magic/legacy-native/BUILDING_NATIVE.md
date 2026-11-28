# Native source and build instructions — v1.0

This download contains the actual mod source/scripts, not a precompiled Longshot/Hookshot game. The user reported successful Hookshot/Longshot tests. Codex did not perform those builds or gameplay tests.

## Inputs

- Windows and Windows PowerShell 5.1; an existing retained native game build with its own `romfs` and matching build tools/Python. Lichii ExeFS mods cannot be installed as native runtime mods by copying the ZIP.
- Game update 131072 / game 1.1.1, main build `E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348`. The patcher refuses unsupported mains or missing/duplicate hook matches.
- Local APIs inspected: Hookshot Builder v3.0.2 and Longshot 3.x. Later versions are not certified. Obtain each port and matching source/tools from its official distribution; use the version that produced the retained game. [Hookshot](https://github.com/NotRexed/Hookshot), [Longshot](https://git.magicbean.dev/MagicBeanDev/Longshot), [Longshot Launcher](https://git.magicbean.dev/MagicBeanDev/LongshotLauncher).
- Port APIs: `host/hos.h`, generated A64 `Ctx`/lookup/store headers, and the port's `nx2/make_game.py` with fresh translation support. These are external build inputs, not missing source for an included mod binary. The generated game-derived headers/code remain local.
- Local syntax validation used Clang 23.1.5 and Python 3.13.14. These are observed validation versions, not recovered versions of the missing Lichii compiler. The native builder uses its own bundled compiler/Python and further dependencies.

Hookshot and Longshot identify themselves as GPL-3.0-or-later; the local Longshot README preserves `Hookshot: Copyright (C) 2026 NotRexed and the Hookshot contributors` and `Longshot: Copyright (C) 2026 the Longshot contributors`. Their other dependencies retain their own notices. No engine/SDK/library executable or copied API header is redistributed here. This is not an exhaustive audit of the ports' full executable dependency graphs; that is required if a separate native executable is ever redistributed.

`DEPENDENCY_INPUTS.json` records hashes of the locally inspected API/build inputs to identify this audit's references. Matching those hashes is not an installer requirement and does not certify every later toolchain.

## Install and rebuild (performed by the user)

1. Use a copied test game and copied test save. Close the native game and builder.
2. Extract the complete ZIP into a folder. Run `Install.cmd`; drag the GAME'S `longshot.exe` or `hookshot.exe` into the prompt, then drag its `.nup` when requested. Do not select the Launcher/Builder EXE.
3. The helper locates matching tools from retained build/launcher records where possible. Custom builds may require the matching tools folder/Python. It copies tools to `<game>/.personal-magic/tools` and installs only the declared mod files. Several GB may be needed. It does not launch the game.
4. Read INSTALLED, then choose whether to rebuild. Choose N to install unchanged native Radiance before one combined rebuild, or Y to rebuild now. `Rebuild.cmd` also accepts dropping the same game EXE onto it.
5. The helper invokes the port's bundled Python and private `nx2/make_game.py --update <game> --work <game>/.personal-magic/work --log ... --no-prepare-shaders` from the private tools directory. The NUP is recorded as read-only recovery input; normal `--update` uses retained game files. The helper retains recorded Hookshot SDK/FSR settings; it cannot guarantee recovery of every Longshot launcher-specific rendering setting. Prefer a copied plain-renderer build for initial validation.
6. Require one `infinite-magic` hook match, and one Radiance match only if installed, with no missing/duplicate/context-register failure. Then perform the tests in TESTING.md.

## Removal

Run this mod's `Uninstall.cmd` for the same game, then rebuild. Removing source alone does not remove an already compiled effect. Shared helper files remain while Radiance is installed. Original builder tools are not edited. Do not mix newer tools into this initial private workspace without a new compatibility audit.

## Source layout

`sources/host/pmagic_infinite_magic.c` is the feature; `pmagic.h` and `pmagic_core.c` are the guest-call helpers. `sources/nx2/pmagic_sites/infinite-magic.json` is its entry hook at main+0x49D8C0. `pmagic_patches.py` integrates it into fresh translated C and validates matches. `mod.json` hashes all installed payloads. `Manage.ps1`, `Easy Setup.ps1` and the CMD files implement the complete mod install/build invocation/removal path. No Suite Manager change is required.

The three shared payloads are byte-identical to the existing native Radiance edition. The Infinite Magic feature differs from the prior TEST source only in its license/provenance comment; executable statements are unchanged. The user reported native tests passed; exact per-case coverage was not separately recorded.
