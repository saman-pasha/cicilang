/* What a library header declares under the program's ask (1.6.166): the program's own definition of a __STDC_WANT_* name is
   its ask still, where a library header's table defines the name too (lk_want.h) */
#ifndef LK_ASK_H
#define LK_ASK_H
#if defined(__STDC_WANT_LIB_EXT1__) && __STDC_WANT_LIB_EXT1__ >= 2
typedef long lk_ask_t;
int lk_ask_two(int);
#else
typedef char lk_ask_t;
#endif
#endif
