/* A library header that defines a __STDC_WANT_* name itself, as Apple's <sys/cdefs.h> defines __STDC_WANT_LIB_EXT1__ where
   the program asked for no strict mode (1.6.166): it is no ask of the program's, and no later #include's configuration */
#ifndef _LK_WANT_H_
#define _LK_WANT_H_
#if !defined(__STDC_WANT_LIB_EXT1__) && !defined(__STRICT_ANSI__)
#define __STDC_WANT_LIB_EXT1__ 1
#endif
#ifndef __has_cpp_attribute
#define __has_cpp_attribute(x) 0
#endif
#if __has_attribute(disable_tail_calls)
#define lk_notail __attribute__((__disable_tail_calls__))
#else
#define lk_notail
#endif
int lk_want_fn(int);
#endif
