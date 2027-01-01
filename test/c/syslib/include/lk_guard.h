/* A header whose raw read is its text (1.6.166): its guard alone, no item in a conditional's arm and no macro in its
   declarations -- its read stays raw, which the reader gate asks (k185) */
#ifndef LK_GUARD_H
#define LK_GUARD_H
#define LK_GUARD_UNUSED 1
typedef int lk_plain_int_t;
typedef unsigned long lk_guard_size_t;
int lk_guard_fn(int);
#endif
