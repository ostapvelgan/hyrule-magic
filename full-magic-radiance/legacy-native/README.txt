Full Magic Radiance v1.0 — LONGSHOT / HOOKSHOT
PixelSage — Hyrule HUD Suite. GPL-3.0-or-later; see LICENSE and NOTICES.txt.
Keeps the native skill-highlight effect eligible at positive full magic; normal below-full visuals and visibility rules remain native.
The user reports Hookshot/Longshot tests passed. This package preserves the
tested gameplay code. Other port/game versions and individual regression cases
are not automatically certified. No precompiled native game is included.

INSTALL: extract this entire ZIP. Close the native game/builder. Run Install.cmd;
drag the GAME'S longshot.exe or hookshot.exe, then the .nup when prompted.
The helper installs source into a private tools copy, confirms INSTALLED, then
asks whether to rebuild. Choose N to install the other independent magic mod
before one combined rebuild, or Y to rebuild now. You control game launch.
No Hyrule HUD Suite Manager update is required. Several GB may be needed.

REMOVE: run this package's Uninstall.cmd for the same game, then Rebuild.cmd.
Source removal alone does not remove a compiled effect. Shared files remain
while the other mod is installed. Original builder tools are not overwritten.

TARGET: game 1.1.1/update 131072/main E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.
API references inspected: Hookshot Builder 3.0.2 and Longshot 3.x. Exact versions
of the user's successful native test executables were not separately recorded.
Unsupported signatures fail closed. Read BUILDING_NATIVE.md for retained-tools
and custom-rendering limits. Do not install this source ZIP as a Lichii mod.
Complete mod source/scripts are in sources/ and this root; see SOURCE_STATUS.md.
