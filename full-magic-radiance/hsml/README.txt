Full Magic Radiance 1.0 (HSML edition) - corresponding source

This is the complete source of the DLLs in the Full Magic Radiance v1.0 (HSML) ZIPs (Standard).
Build: native\runtime\build.ps1 (llvm-mingw clang, Python for tools\gen_sites.py); the variant is chosen by its
include folder in native\runtime\mods.json. See LICENSE.txt and the notices in each file.
Full Magic Radiance's gameplay code (native/runtime/mods/full-magic-radiance/upstream/) is the released v1.0 source,
byte for byte. radiance_rt.c and radiance-runtime.json are the runtime form of its native guard site (the analysis
is written in radiance_rt.c); hhs_rt.c's HHS_RT_CALLSITES redirects the guarded calls. tests/callsite_harness.c
checks that mechanism offline; tools/scan_callsites.py lists the call sites in an exe.
