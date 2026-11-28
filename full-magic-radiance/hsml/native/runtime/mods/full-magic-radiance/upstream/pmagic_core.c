/* GPL-3.0-or-later; safe guest-memory/call pattern adapted from HHS core.
 * Standalone namespace: installing/removing HUD Suite does not own these files.
 */
#include "pmagic.h"
#include <stdlib.h>
#include <string.h>
uint64_t pm_u64(uint64_t a) { uint64_t v=0;const void*p=a>=0x100000?hos_guest_range(a,8):NULL;if(p)memcpy(&v,p,8);return v; }
uint32_t pm_u32(uint64_t a) { uint32_t v=0;const void*p=a>=0x100000?hos_guest_range(a,4):NULL;if(p)memcpy(&v,p,4);return v; }
uint8_t pm_u8(uint64_t a) { const uint8_t*p=a>=0x100000?hos_guest_range(a,1):NULL;return p?*p:0; }
int pm_store8(uint64_t a,uint8_t v) { if(a<0x100000||!hos_guest_range(a,1))return 0;recomp_store8(NULL,a,v);return 1; }
static uint64_t pm_invoke(Ctx*c,uint32_t off,const uint64_t*a,int n) {
    A64Fn fn=a64_lookup(PM_M(off));if(!fn)return 0;
    Ctx saved=*c;for(int i=0;i<n;i++)c->x[i]=a[i];c->x[30]=0;fn(c);
    uint64_t r=c->x[0];*c=saved;return r;
}
uint64_t pm_call(Ctx*c,uint32_t off,uint64_t a0,uint64_t a1) { const uint64_t a[]={a0,a1};return pm_invoke(c,off,a,2); }
uint64_t pm_call5(Ctx*c,uint32_t off,uint64_t a0,uint64_t a1,uint64_t a2,uint64_t a3,uint64_t a4) { const uint64_t a[]={a0,a1,a2,a3,a4};return pm_invoke(c,off,a,5); }
uint64_t pm_scratch(Ctx*c,uint64_t*saved,size_t n) {
    *saved=c->x[31];c->x[31]=(c->x[31]-n-64)&~15ULL;
    void*p=hos_guest_range(c->x[31],n);if(p){memset(p,0,n);HOS_WRITTEN(p,n);}return p?c->x[31]:0;
}
void pm_scratch_end(Ctx*c,uint64_t saved) { c->x[31]=saved; }
int pm_env_on(const char*name) {
    const char*v=getenv(name);return !v||(strcmp(v,"0")&&strcmp(v,"off")&&strcmp(v,"false")&&strcmp(v,"no"));
}
