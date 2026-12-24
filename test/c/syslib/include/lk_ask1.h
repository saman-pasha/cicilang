/* What a library header declares where a __STDC_WANT_* name is 1, its own text asking the name (1.6.214): after lk_want.h, whose
   table defines it, clang reads the first branch */
#ifndef LK_ASK1_H
#define LK_ASK1_H
#if __STDC_WANT_LIB_EXT1__ >= 1
typedef long lk_ask1_t;
#else
typedef char lk_ask1_t;
#endif
#endif
