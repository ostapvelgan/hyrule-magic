# Architecture — magic mods
- **Lichii:** Infinite Magic is a freestanding C module (`subsdk3`, `SOURCE/src/infinite_magic.c` + `module.S`, linked with `link.ld`) plus an
  IPS hook; Full Magic Radiance is IPS-only (a short assembly patch, built by `build_radiance_lichii.py`).
- **HSML:** `pmagic_core.c` + the feature file under `*/hsml/native/runtime/mods/<mod>/upstream/` compiled with the Hyrule HUD Suite runtime adapter
  (`hhs_rt.c`, `include/hos.h`); sites in the `*.json` next to them.
- **Legacy native:** the same feature code compiled into Longshot/Hookshot by the retired rebuild installer.
Upstream reference snapshot for Infinite Magic: `infinite-magic/hsml/native/runtime/mods/infinite-magic/UPSTREAM_REFERENCE/Wayfarer/`.
