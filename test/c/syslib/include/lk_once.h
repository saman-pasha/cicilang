/* No include guard: a dead group, a group of two arms and a group that no build takes (1.6.166) */
#pragma once
#if 0
typedef double lk_once_t;
#endif
#ifdef __LP64__
typedef long lk_once_t;
#else
typedef int lk_once_t;
#endif
#if defined(__LK_NO_SUCH_MACRO__)
typedef struct { char c[3]; } lk_absent_t;
int lk_absent_fn(void);
#endif
