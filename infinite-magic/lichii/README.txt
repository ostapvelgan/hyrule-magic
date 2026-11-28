INFINITE MAGIC v1.0 — LICHII
SOURCE-INCLUDED REPLACEMENT BUILD — IN-GAME VALIDATION REQUIRED BEFORE PUBLIC RELEASE

PixelSage — Hyrule HUD Suite
Magic-refill implementation adapted from Wayfarer by MelianLuthien
https://github.com/MelianLuthien/Wayfarer
License: GNU GPL version 3 only (GPL-3.0-only).

FUNCTION
Automatically replenishes legitimately obtained magic up to the current
capacity. Does not grant the Magic Meter, increase capacity, or alter health,
Rupees or equipment. No cheat menu or manual toggle. Full Magic Radiance
is a separate, optional visual-only mod.

INSTALL IN LICHII (for gameplay validation)
1. Back up any important saves and close Lichii completely.
2. DISABLE/REMOVE THE PRIOR Infinite Magic edition, including older test builds.
3. Import this ZIP using Lichii's mod manager, or place its title-ID mod folder
   into the game's mod data location if your installation uses manual imports.
4. Confirm only ONE Infinite Magic edition is enabled, then launch the game.
5. Test with normal and upgraded magic and with Full Magic Radiance, if used.

REMOVE
Close Lichii and disable/remove this Infinite Magic mod. It does not edit saves.

COMPATIBILITY NOTES
Target game update 131072 / main build ID E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.
Uses subsdk3 and native hook/bridge locations. Incompatible with another
mod owning subsdk3, the same hook, code cave or bridge, including full Wayfarer.
The existing installed mod set should be checked for conflicts. The original
working Infinite Magic module was 2038 bytes; this *replacement* is 1968 bytes.
The executable has changed, so previously successful tests of the older module
DO NOT validate this replacement.

SOURCE AND ATTRIBUTION
The complete available source for THIS replacement's module/IPS, linker script,
compiler/build script and modeled-game validation harness are in SOURCE/.
This is NOT recovery of the historical source for the earlier working module.
BUILD_AND_SOURCE.md explains building and validating the new implementation.
The provided GPLv3 LICENSE and THIRD_PARTY_NOTICES.md retain upstream credit.
SOURCE/UPSTREAM_REFERENCE is optional provenance material, not a replacement
for the actual mod source.

PUBLIC RELEASE STATUS
Do not upload this candidate to GameBanana until the replacement has passed
actual Lichii gameplay tests (loading, magic refills, upgraded magic, transitions,
Radiance coexistence and compatibility with the enabled mod set).
