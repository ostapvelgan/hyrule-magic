FULL MAGIC RADIANCE v1.0 — LICHII
PixelSage — Hyrule HUD Suite. GNU GPL version 3 or later; see LICENSE/NOTICES.txt.
Uses the game's native skill-highlight appearance while acquired magic is full.
Below full, native skill/Lens eligibility and fading resume. No magic amounts,
spell effects, gameplay events, refill sounds or HUD visibility rules are edited.
Infinite Magic is optional. User-reported working gameplay; IPS bytes unchanged.

INSTALL: save and close Lichii. Disable old Magic Glow/Radiance editions, import
this ZIP and enable ONE Radiance edition. Install Infinite Magic separately if
wanted. REMOVE: close Lichii and disable/remove only Radiance.

TARGET: game 1.1.1/update 131072/main E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.
Initial Lichii environment: Build 177; other versions/hardware not certified.
Uses main hook 0x2CFE80 and cave [0x3C463A0,0x3C463C4). No subsdk, RomFS,
resource-size table, game installation or save change is part of this package.

SOURCE: SOURCE/build_radiance_lichii.py contains the actual assembly condition
and complete standalone IPS generator. See SOURCE/BUILDING.md. It reproduces
the existing tested IPS exactly; the gameplay implementation was not changed.
