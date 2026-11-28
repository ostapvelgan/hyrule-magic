/* Full Magic Radiance: native port of user-confirmed skill-highlight candidate 02.
 * GPL-3.0-or-later; original game's animations/visibility/consumption stay native.
 */
#include "pmagic.h"
#include <string.h>

/* Core 7 guard before native frame read at main+0x2CFE7C. On a full meter,
 * perform that exact leaf call and continue at the existing allowed label.
 * Otherwise the original call and predicate run unchanged.
 */
int pm_magic_radiance_full(Ctx *c) {
    if (!pm_env_on("HOS_MAGIC_RADIANCE")) return 0;
    uint64_t controller = c->x[19];
    if (!controller || !hos_guest_range(controller, 0x94)) return 0;
    int32_t current = (int32_t)pm_u32(controller + 0x88);
    int32_t maximum = (int32_t)pm_u32(controller + 0x90);
    if (maximum <= 0 || current != maximum) return 0;
    A64Fn read_frame = a64_lookup(PM_M(0x2D2B70));
    if (!read_frame || !hos_guest_range(c->x[0] + 0x18, 4)) return 0;
    Ctx frame = *c;
    frame.x[30] = PM_M(0x2CFE80);
    read_frame(&frame);
    /* Verified native leaf: ldr s0,[x0,#0x18]; ret. Its only architectural
     * outputs here are v0 and the BL return address. No skill event is sent.
     */
    memcpy(c->vreg[0], frame.vreg[0], sizeof(c->vreg[0]));
    c->x[30] = PM_M(0x2CFE80);
    return 1;
}
