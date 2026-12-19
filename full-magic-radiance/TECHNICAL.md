# Full Magic Glow v1.0 — experimental native visual-state patch

**Current status: candidate 01 FAILED the user's visual test and is superseded.**
It did not show the requested glow. Keep its ZIP/source as evidence; disable it.
Use candidate `full-magic-preview-02`, built by `build_preview.py` and validated
by `validate_preview.py`, for the next user test. The historical analysis below
describes candidate 01, not a working effect.

Candidate 02 targets the native skill-button highlight, `BeforeMpUseIn` at
controller `+0x68`, rather than starting `GlowLoop` by itself. The native layout
contains `N_BeforeMpUseParticle_00` and `W_BeforeMpUseGlow_00` in addition to the
loop resources. Initializer instructions at `0x33BDD84` resolve the exact
`BeforeMpUseIn` name. The original update at `0x2CFE64` derives its eligibility
from reserved MP use and Lens state, then evaluates the branch at `0x2CFE80`.

Replace that single TBNZ with a branch to `[0x3C463A0,0x3C463C4)`. A positive
maximum with current == maximum takes the native allowed continuation
`0x2CFE84`; otherwise the original `w23` predicate selects its original
continuation (`0x2CFE84` or `0x2CFE8C`). Both distant branches use unconditional B.
The existing code starts the highlight only from frame zero. Its nonzero frame
then admits the existing GlowLoop automatically. Underfull idle meters take the
native reverse/fade-out path; the native loop subsequently stops at frame zero.
Native skill and Lens previews below full retain their original predicate.
No gameplay input, skill event, magic change or refill sound is manufactured.

Candidate 02 has 143 passing checks: signatures/ZIP/conflict inspection, gate
truth tables for native predicates and positive/zero/invalid capacities, plus
bounded execution of the native start/reverse/loop branches. Simulated animation
APIs/frame progression verify the intended control flow, not the rendered look
or real object-field values. User appearance/gameplay confirmation remains open.
The cave is after the registered built-in end `0x3C46394` and before Bunny Hood
`0x3C46400`; it does not overlap the Hylian draft reservation or candidate 01's
cave. The two glow candidates are still alternatives: never enable them together.

Candidate 02 package: `dist/Full Magic Glow v0.2 Skill Highlight TEST (Lichii).zip`.
Manifest/results: `out/preview-02/manifest.json`, `out/preview-02/validation.json`.

## Historical candidate 01 — do not install

Candidate `full-magic-glow-01`, Lichii Build 177, main
`E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348`. Personal use; gameplay pending.

The original meter controller's initializer at `0x33BDCE0` resolves `TraceRatio`,
`GaugeRatio`, `GaugeMax`, `GaugeColor`, Lens/preview/refill animations and
`GlowLoop`. The initializer binds `GlowLoop` to controller `+0x80`; the native
`PaMpGauge_00` layout includes the existing glow and particle resources matching
the supplied visual references. These resources are reused, not copied or drawn
by a new overlay.

The meter update at `0x2CFDC0` eventually starts/stops that animation according
to Lens/preview state. At `0x2CFF30`, replace only the original
`ldr x8, [x19, #0x58]` with a branch to a 36-byte condition at
`[0x3C46FC0, 0x3C46FE4)`. Read controller current `+0x88` and maximum `+0x90`.
If maximum is positive and current equals maximum, branch to the existing
start-if-inactive path `0x2D0138`. Otherwise replay the original instruction and
continue at `0x2CFF34`. Conditional branches stay local; the distant target uses
an unconditional B (the AArch64 conditional branch range is insufficient).

The existing path tests animation speed and calls native `0xBACE80` only when
inactive. Underfull meters resume normal behavior, including native Lens/preview
effects; the persistent full-meter override is gone. Ordinary native temporary
glows can therefore still occur below full. No sound/refill/gameplay function,
magic value, visibility flag, parent layout, save or acquisition rule is patched.
No module, BSS, subsdk slot, RomFS file or Infinite Magic dependency is added.

All known installed IPS variants, actual Lichii HUD release IPS ranges and
registered built-in reservations were checked, along with the draft weapons
mapping cave `[0x3C46E20,0x3C46FBA)`. No overlap was found. The obsolete tunic
effect-trace diagnostic is not an installed/approved gameplay dependency and
must not be enabled with the draft weapons hooks that share its cave.

759 static/bounded CPU assertions pass. The CPU harness executes the actual
patched condition and native start/stop branch instructions, intercepting the
engine's animation APIs. It tests sustained full/partial/empty/refilled states,
48/96 and arbitrary positive capacities, invalid/zero capacity and overfull
values, and verifies no repeated animation restart across stable frames.
This does not exercise the real renderer, sound engine, spell consumption,
menus, cutscenes or actual in-game field population. Those remain user tests.

The user's current launch log shows this IPS being applied alongside Infinite
Magic and the existing Lichii suite. Patch application is not a reported gameplay
pass. Native Longshot bundles are a different runtime; this IPS does not port
unchanged to Longshot or Hookshot. Build 341 remains unverified.

Build: `python -I -X utf8 build.py (in the original development folder)`.
Validate: `python -I -X utf8 validate.py (in the original development folder)`.
Exact ZIP/files/signatures and checks are recorded in `out/manifest.json` and
`out/validation.json`. User-controlled install/remove and gameplay steps are in
the package README. Working tunics/HUD/Infinite Magic files remain untouched.

## Linux `.so` (HSML edition)
On Linux HSML can relocate the prologue of `f_802f2b70`, so the `.so` hooks that function directly and acts only for the call that returns to `0x802efe80`; on Windows the DLL keeps the call-site patch. The Linux form has no exact-count guard: on another game build, at worst the glow stays off.
