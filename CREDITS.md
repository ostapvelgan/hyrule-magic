# Credits — Infinite Magic and Full Magic Radiance

- **MelianLuthien** — original *Wayfarer* magic-refill implementation adapted by Infinite Magic (GPL-3.0-only). No endorsement implied.
- **PixelSage** — standalone/HSML integration, compatibility work, Full Magic Radiance, testing, releases.
- Development assistance: Claude (Anthropic) — listed as contributor on GameBanana; Codex (OpenAI).

## Third-party components and references
- **HSML** runtime mod loader by **Clausioporosis** (copyright notice "Copyright (c) 2026 ClaudioSchmidt"), MIT —
  https://gamebanana.com/mods/741559. Only its API header is included; HSML itself is installed separately.
- **Zstandard** — Meta Platforms, Inc. and affiliates, BSD-3-Clause.
- **Longshot** (Magic Bean) — GPL-3.0-or-later; `hos.h` re-declares Longshot/Hookshot's host interface. https://git.magicbean.dev/MagicBeanDev/Longshot
- **a64-kit** guest model (via Longshot/Hookshot; translator from suyu, GPL-2.0-or-later) — the register-context layout `hos.h` mirrors.
- **Hookshot** — the recompilation the HSML editions were first played on.
- **ostapvelgan** — Linux port (native `.so` build, CI)
