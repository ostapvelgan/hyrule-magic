/* SPDX-License-Identifier: GPL-3.0-only
 * Infinite Magic: adapted from MelianLuthien / Wayfarer magic implementation.
 * https://github.com/MelianLuthien/Wayfarer
 * Review revision: 5d1a4a07ae4a892f5dfcccf4d1d743fb7601e1d6; original imported revision unknown.
 * PixelSage — Hyrule HUD Suite standalone/native integration, with Codex assistance.
 * Modified 2026-11-21 for v1.0: provenance/license comment only; statements unchanged.
 */
#include "pmagic.h"
#include <string.h>

enum {
    IM_EVENT = 0xBCC100, IM_BOOL_GET = 0x20FD90,
    IM_GET = 0x17B3B0, IM_SET = 0x9B39E0,
    IM_MAGIC_COMPONENT = 0x944E50, IM_FILL = 0x2E80F80,
    IM_LINK_VTABLE = 0x4B25E18, IM_STATE_VTABLE = 0x4B4C460,
    IM_MAGIC_VTABLE = 0x4B4DFC0,
    IM_LOADING = 0xEF2B60C2u, IM_MAX = 0x39E8A20Du, IM_CURRENT = 0xCBCA2F4Du
};

/* The hooked update belongs to a component; +0x18 is its owning actor.
 * Preserve the working module's identity checks before calling game functions.
 */
static uint64_t im_player(uint64_t update) {
    uint64_t actor = pm_u64(update + 0x18);
    if (!actor || pm_u64(actor) != PM_M(IM_LINK_VTABLE)) return 0;
    uint64_t components = pm_u64(actor + 0x270);
    uint64_t state = pm_u64(components + 0x320);
    if (!components || !state || pm_u64(state + 0x18) != actor || state < 0x1d50) return 0;
    if (pm_u64(state - 0x1d50) != PM_M(IM_STATE_VTABLE)) return 0;
    uint64_t resource = pm_u64(state - 0x1d40);
    if (!resource) return 0;
    static const unsigned char name[] = "Player";
    for (size_t i = 0; i < sizeof(name); ++i)
        if (pm_u8(resource + 0x58 + i) != name[i]) return 0;
    return actor;
}

void pm_infinite_magic_tick(Ctx *c) {
    static unsigned ticks;
    if (!pm_env_on("HOS_INFINITE_MAGIC")) return;
    uint64_t actor = im_player(c->x[0]);
    if (!actor || ++ticks % 3) return; /* same cadence as the working Lichii module */
    uint64_t gd = pm_u64(pm_u64(PM_M(PM_GAMEDATA_CELL)));
    uint64_t ev = pm_u64(pm_u64(PM_M(PM_EVENT_CELL)));
    uint64_t pouch = pm_u64(PM_M(0x4E78E28));
    if (!gd || !ev || !pouch || !hos_guest_range(pouch + 0x3bc0, 8)) return;
    if (pm_call(c, IM_EVENT, ev, 0)) return;

    uint64_t saved_sp, scratch = pm_scratch(c, &saved_sp, 16);
    if (!scratch) { pm_scratch_end(c, saved_sp); return; }
    pm_store8(scratch, 1);
    if (!pm_call5(c, IM_BOOL_GET, gd, scratch, IM_LOADING, 0, 0) || pm_u8(scratch)) goto done;
    uint64_t data_context = pouch + 0x3bc0;
    if (!pm_call5(c, IM_GET, gd, scratch + 4, data_context, IM_MAX, 0) ||
        !pm_call5(c, IM_GET, gd, scratch + 8, data_context, IM_CURRENT, 0)) goto done;
    int32_t maximum = (int32_t)pm_u32(scratch + 4);
    int32_t current = (int32_t)pm_u32(scratch + 8);
    if (maximum < 1 || maximum > 480 || current < 0 || current > 480) goto done;

    uint64_t magic = pm_call(c, IM_MAGIC_COMPONENT, actor, 0);
    if (magic && hos_guest_range(magic, 0x1bc0) &&
        pm_u64(magic) == PM_M(IM_MAGIC_VTABLE) && pm_u64(magic + 0x18) == actor) {
        int32_t shown = (int32_t)pm_u32(magic + 0x1bbc);
        int32_t busy = (int32_t)pm_u32(magic + 0x1b90);
        if (shown >= 0 && shown < maximum && busy <= 0)
            pm_call(c, IM_FILL, magic, 0);
    }
    if (current < maximum)
        pm_call5(c, IM_SET, gd, (uint32_t)maximum, data_context, IM_CURRENT, 0);
done:
    pm_scratch_end(c, saved_sp);
}
