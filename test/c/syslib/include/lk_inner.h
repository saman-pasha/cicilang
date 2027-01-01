#if !defined _LK_OUTER_H
# error "Never use <lk_inner.h> directly; include <lk_outer.h> instead."
#endif
#ifndef _LK_INNER_H
#define _LK_INNER_H 1
#ifdef __LK_NO_SUCH_MACRO__
typedef char lk_inner_t;
#else
typedef long lk_inner_t;
#endif
#define lk_inner_constant(x) ((x) + 100)
static __inline int lk_inner_pick(int x) { return lk_inner_constant(x); }
#endif
