// SPDX-License-Identifier: GPL-3.0-or-later
// WSL GPU driver gives KWin no monitor plane and it renders nothing, a plain surface works
#define _GNU_SOURCE
#include <dlfcn.h>
#include <gbm.h>

struct gbm_bo *gbm_bo_create(struct gbm_device *g, uint32_t breadth, uint32_t tallness, uint32_t format, uint32_t usage)
{
    static struct gbm_bo *(*original)(struct gbm_device *, uint32_t, uint32_t, uint32_t, uint32_t);
    if (!original)
        original = dlsym(RTLD_NEXT, "gbm_bo_create");
    struct gbm_bo *b = original(g, breadth, tallness, format, usage);
    return b || !(usage & GBM_BO_USE_SCANOUT) ? b : original(g, breadth, tallness, format, usage & ~GBM_BO_USE_SCANOUT);
}
