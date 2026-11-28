/* SPDX-License-Identifier: GPL-3.0-only
 * Infinite Magic: sourced Lichii replacement, not recovered original source.
 * Magic routine/player checks and freestanding initialization adapted from
 * MelianLuthien / Wayfarer: https://github.com/MelianLuthien/Wayfarer
 * Reviewed revision 5d1a4a07ae4a892f5dfcccf4d1d743fb7601e1d6.
 * Wayfarer acknowledges Hookshot and fxbii.dev's Hyrule Cheat Menu research.
 * PixelSage — Hyrule HUD Suite integration; developed with OpenAI Codex.
 * 2026-11-21: new complete buildable source for a separately tested module.
 */
typedef unsigned long long u64;
typedef unsigned int u32;
typedef unsigned char u8;
typedef struct { u64 base, size; u32 type, attr, perm, ipc, dev, pad; } MemInfo;

u64 im_main;
u64 im_resume;
static u32 im_ticks;
extern char im_actor_thunk[];

enum {
    BRIDGE = 0x4e9f900, CAVE = 0x3c46bc0,
    GD = 0x4c7e180, EVENT = 0x4c7e090, POUCH = 0x4e78e28,
    GET_INT = 0x17b3b0, SET_INT = 0x9b39e0, GET_BOOL = 0x20fd90,
    IS_EVENT = 0xbcc100, GET_MAGIC = 0x944e50, FILL_MAGIC = 0x2e80f80,
    PLAYER_VT = 0x4b25e18, STATE_VT = 0x4b4c460, MAGIC_VT = 0x4b4dfc0
};
#define LOADING_HASH 0xef2b60c2u
#define MAX_HASH 0x39e8a20du
#define CURRENT_HASH 0xcbca2f4du
#define WORD(a) (*(u64 *)(a))

static int query(u64 address, MemInfo *out) {
    register u64 x0 __asm__("x0") = (u64)out;
    register u64 x1 __asm__("x1") = 0;
    register u64 x2 __asm__("x2") = address;
    __asm__ volatile("svc #6" : "+r"(x0), "+r"(x1), "+r"(x2) :
                     : "x3", "x4", "x5", "x6", "x7", "memory", "cc");
    return (int)x0;
}

static void log_message(const char *text, u64 length) {
    register u64 x0 __asm__("x0") = (u64)text;
    register u64 x1 __asm__("x1") = length;
    __asm__ volatile("svc #0x27" : "+r"(x0), "+r"(x1) :
                     : "x2", "x3", "x4", "x5", "x6", "x7", "memory", "cc");
}
#define LOG(s) log_message(s, sizeof(s)-1)

static int title_matches(void) {
    register u64 x0 __asm__("x0") = 0;
    register u64 x1 __asm__("x1") = 0x12;
    register u64 x2 __asm__("x2") = 0xffff8001u;
    register u64 x3 __asm__("x3") = 0;
    __asm__ volatile("svc #0x29" : "+r"(x0), "+r"(x1), "+r"(x2), "+r"(x3) :
                     : "x4", "x5", "x6", "x7", "memory", "cc");
    return x0 == 0 && x1 == 0x0400486024dec000ull;
}

void im_tick(void *component) {
    u64 base = im_main;
    if (!component || !base) return;
    u64 actor = WORD((u64)component + 0x18);
    if (!actor || WORD(actor) != base + PLAYER_VT) return;
    u64 state = WORD(actor + 0x270);
    if (!state) return;
    state = WORD(state + 0x320);
    if (state < 0x1d50 || WORD(state + 0x18) != actor ||
        WORD(state - 0x1d50) != base + STATE_VT) return;
    const u8 *name = (const u8 *)WORD(state - 0x1d40);
    if (!name || name[0x58] != 'P' || name[0x59] != 'l' ||
        name[0x5a] != 'a' || name[0x5b] != 'y' || name[0x5c] != 'e' ||
        name[0x5d] != 'r' || name[0x5e] != 0) return;
    if (++im_ticks % 3) return;

    u64 gh = WORD(base + GD), eh = WORD(base + EVENT), pouch = WORD(base + POUCH);
    if (!gh || !eh || !pouch) return;
    void *gd = (void *)WORD(gh), *event = (void *)WORD(eh);
    if (!gd || !event) return;
    if (((int (*)(void *, int))(base + IS_EVENT))(event, 0)) return;
    u8 loading = 1;
    if (!((int (*)(void *, u8 *, u32))(base + GET_BOOL))(gd, &loading, LOADING_HASH) || loading) return;
    void *context = (void *)(pouch + 0x3bc0);
    int maximum = 0, current = 0;
    int (*get)(void *, int *, void *, u32) = (void *)(base + GET_INT);
    if (!get(gd, &maximum, context, MAX_HASH) ||
        !get(gd, &current, context, CURRENT_HASH) ||
        maximum < 1 || maximum > 480 || current < 0 || current > 480) return;

    u64 magic = ((u64 (*)(u64))(base + GET_MAGIC))(actor);
    MemInfo info;
    if (magic && query(magic, &info) == 0 && (info.perm & 1) &&
        magic >= info.base && magic - info.base <= info.size &&
        info.size - (magic - info.base) >= 0x1bc0 &&
        WORD(magic) == base + MAGIC_VT && WORD(magic + 0x18) == actor) {
        int shown = *(int *)(magic + 0x1bbc), busy = *(int *)(magic + 0x1b90);
        if (shown >= 0 && shown < maximum && busy <= 0)
            ((void (*)(u64))(base + FILL_MAGIC))(magic);
    }
    if (current < maximum)
        ((void (*)(void *, int, void *, u32))(base + SET_INT))(gd, maximum, context, CURRENT_HASH);
}

void im_init(void) {
    LOG("[InfiniteMagic SRC1] init\n");
    if (!title_matches()) return;
    MemInfo info;
    u64 cursor = (u64)(void *)&im_init, base = 0;
    for (int i = 0; i < 64; ++i) {
        if (query(cursor, &info)) break;
        if (info.perm == 5 && info.size == 0x3c47000 &&
            *(u32 *)(info.base + 4) == 0x3c4705c) {
            base = info.base;
            break;
        }
        if (!info.base) break;
        cursor = info.base - 1;
    }
    if (!base) { LOG("[InfiniteMagic SRC1] main not found\n"); return; }
    u64 slot = base + BRIDGE;
    if (query(slot, &info) || (info.perm & 3) != 3 || slot < info.base ||
        slot - info.base > info.size || info.size - (slot - info.base) < 8) {
        LOG("[InfiniteMagic SRC1] bridge unavailable\n"); return;
    }
    if (WORD(slot)) { LOG("[InfiniteMagic SRC1] bridge occupied\n"); return; }
    im_main = base;
    im_resume = base + CAVE + 16;
    *(volatile u64 *)slot = (u64)im_actor_thunk;
    __asm__ volatile("dmb ish" ::: "memory");
    LOG("[InfiniteMagic SRC1] hook installed\n");
}
