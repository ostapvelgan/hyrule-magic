/* (hhs runtime) Diagnostic build only (-DHHS_RT_DIAG): a few hsml.log lines from inside the hooks, so a game start shows
   what the host hands the mod and which registers a site is entered with. Never part of a release. Builds for Windows and Linux. */
#ifdef HHS_RT_DIAG
#include "hhs_rt.h"
#include <string.h>

static int lines;       /* lines written so far (a budget, so a hot site cannot flood the log) */
static int64_t next_ns[8];

static int budget(int k, int every_ms) {
    if (__atomic_load_n(&lines, __ATOMIC_RELAXED) > 160) return 0;
    const int64_t now = hos_now_ns();
    if (now < next_ns[k]) return 0;
    next_ns[k] = now + (int64_t)every_ms * 1000000;
    __atomic_add_fetch(&lines, 1, __ATOMIC_RELAXED);
    return 1;
}

void hhs_rt_diag_lookup(uint64_t addr, A64Fn got, uint64_t hsml_host) {
    static uint64_t seen[48];
    static int n;
    for (int i = 0; i < n; i++) if (seen[i] == addr) return;
    if (n >= 48) return;
    seen[n++] = addr;
    hhs_rt_log("diag lookup f_%llx -> %p (HSML HostOf %llx)%s", (unsigned long long)addr, (void *)got,
               (unsigned long long)hsml_host, (uint64_t)got == hsml_host ? "" : "  <-- differs");
}

void hhs_rt_diag_site(Ctx *c, const char *id) {
    if (!budget(0, 500)) return;
    hhs_rt_log("diag site %s: x0=%llx x1=%llx x30=%llx sp=%llx", id, (unsigned long long)c->x[0], (unsigned long long)c->x[1],
               (unsigned long long)c->x[30], (unsigned long long)c->x[31]);
}
#endif
