/* Personal native magic mods, GPL-3.0-or-later. HHS guest-call helpers adapted
 * from the user's existing Hyrule HUD Suite core; no Manager dependency. */
#ifndef PERSONAL_MAGIC_H
#define PERSONAL_MAGIC_H
#include "hos.h"
#include <stddef.h>
#include <stdint.h>
#define PM_MAIN 0x80020000ULL
#define PM_M(off) (PM_MAIN+(uint64_t)(off))
enum { PM_GAMEDATA_CELL=0x4C7E180, PM_EVENT_CELL=0x4C7E090 };
uint64_t pm_u64(uint64_t a);
uint32_t pm_u32(uint64_t a);
uint8_t pm_u8(uint64_t a);
int pm_store8(uint64_t a,uint8_t v);
uint64_t pm_call(Ctx *c,uint32_t off,uint64_t a0,uint64_t a1);
uint64_t pm_call5(Ctx *c,uint32_t off,uint64_t a0,uint64_t a1,uint64_t a2,uint64_t a3,uint64_t a4);
uint64_t pm_scratch(Ctx *c,uint64_t *saved,size_t n);
void pm_scratch_end(Ctx *c,uint64_t saved);
int pm_env_on(const char *name);
#endif
