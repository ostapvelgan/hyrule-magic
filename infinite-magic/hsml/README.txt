Infinite Magic 1.0 (HSML edition) - corresponding source

This is the complete source of the DLLs in the Infinite Magic v1.0 (HSML) ZIPs (Standard).
Build: native\runtime\build.ps1 (llvm-mingw clang, Python for tools\gen_sites.py); the variant is chosen by its
include folder in native\runtime\mods.json. See LICENSE.txt and the notices in each file.
Infinite Magic's gameplay code (native/runtime/mods/infinite-magic/upstream/) is the released Infinite Magic v1.0
source, byte for byte; only how it attaches to the game differs (an HSML function-entry hook instead of a rebuilt
executable). UPSTREAM_REFERENCE/ keeps the selected Wayfarer references with their original headers.
