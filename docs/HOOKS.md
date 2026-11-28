# Hooks — Hyrule Magic

Where the mod attaches to the game. Addresses are offsets into the game's `main` executable
(title 0400486024DEC000, update v131072, Build ID E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348).
On the PC recompilations a main offset `X` is the guest function `f_<0x80020000 + X>` (e.g. 0x340A498 → `f_8342A498`).

## Lichii edition — IPS records of the published packages

Every record the published IPS writes. Hook sites get a branch into a bridge in main's code cave; the bridge jumps
through a pointer slot that the mod's `subsdk` module fills at start-up (so the patch is inert without the module).

### `infinite_magic_v10_lichii_.zip`

| Main offset | Bytes | Registry note |
|---|---|---|
| 0x49D9C0 | 4 |  |
| 0x3C46CC0 | 24 |  |

### `full_magic_radiance_v10_lichii_.zip`

| Main offset | Bytes | Registry note |
|---|---|---|
| 0x2CFF80 | 4 |  |
| 0x3C464A0 | 36 |  |

## HSML edition — hook sites (compiled into the DLL)

Kinds: `call` = the call instruction at `at` (to `target`) is redirected to the host function;
`entry` = a hook on a function's first instruction; `guard`/`callee` see the site file's `about`.

### `infinite-magic/hsml/native/runtime/mods/infinite-magic/upstream/infinite-magic.json` — Infinite Magic

> Magic-only port of the verified Lichii refill; no actor-pack replacement or health code.

| id | kind | at | target | host function |
|---|---|---|---|---|
| player_update | entry |  |  | `pm_infinite_magic_tick` |

### `full-magic-radiance/hsml/native/runtime/mods/full-magic-radiance/radiance-runtime.json` — Full Magic Radiance

> Runtime form of upstream/magic-radiance.json's guard full_highlight (function 0x2CFDC0, at 0x2CFE7C, target 0x2D2B70, label 0x2D0434). Analysis: radiance_rt.c.

| id | kind | at | target | host function |
|---|---|---|---|---|
| full_highlight | callsite | 0x2CFE7C | 0x2D2B70 | `hhs_rad_full_highlight` |
