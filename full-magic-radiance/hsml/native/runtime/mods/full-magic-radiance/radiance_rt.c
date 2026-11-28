/* SPDX-License-Identifier: GPL-3.0-or-later
 * Full Magic Radiance, HSML edition: the runtime form of the native guard site "full_highlight".
 * Part of Full Magic Radiance (GPL-3.0-or-later); the gameplay host pm_magic_radiance_full is the released v1.0 code,
 * unchanged (upstream/pmagic_magic_radiance.c).
 *
 * The native guard (Core 7, magic-radiance.json): in f_802efdc0, before the call at main+0x2CFE7C to the frame read
 * f_802f2b70 (ldr s0,[x0,#0x18]; ret), a nonzero host result skips the call and goes to the label main+0x2D0434.
 * Lifted code after that call (Hookshot 3.0.2 and Longshot 3.0.0 lifts, identical):
 *
 *     f_802f2b70(c);                                  x30 = 0x802efe80
 *     if (c->x[23] & 1) goto L_802efe8c;              x23 = x20 | ([x19+0x8C] < 1), set just before the call
 *     if ((int32_t)c->x[21] >= 1) goto L_802f0434;    x21 = [x19+0x88], the current magic
 *
 * On a full meter (the host's own test: current == maximum > 0) the second branch is always taken, so the native goto
 * is the same as "x23 bit 0 clear" here. x23 is dead after that branch: every later read in f_802efdc0 follows a new
 * assignment (in the blocks at guest 0x802eff8c and 0x802f0290) or is the epilogue's restore of the caller's value. HSML cannot
 * hook f_802f2b70 (its prologue cannot be moved), so the runtime redirects the 5 direct calls to it from f_802efdc0
 * (HHS_RT_CALLSITES) and this runs only for the one with x30 = 0x802efe80:
 *   - host 0 (not full, or HOS_MAGIC_RADIANCE=0): the original call and predicate run unchanged;
 *   - host 1: the host did the frame read (v0) itself, as natively; clearing x23 bit 0 makes the game's own
 *     predicate continue at the allowed label, exactly where the native guard goes.
 */
#include "hhs_rt.h"

int pm_magic_radiance_full(Ctx *c);

int hhs_rad_full_highlight(Ctx *c) {
    if (!pm_magic_radiance_full(c)) return 0;
    c->x[23] &= ~1ULL;
    return 1;
}
