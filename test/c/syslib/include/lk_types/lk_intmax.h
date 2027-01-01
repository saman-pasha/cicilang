/* A library header's typedef under a conditional of a predefined macro, the form of Apple's <_types/_intmax_t.h> (1.6.166):
   read raw, the three typedefs of one name stood, the first of a name that no run expanded */
#ifndef _LK_INTMAX_T
#define _LK_INTMAX_T
#ifdef __INTMAX_TYPE__
/* If the compiler has defined its own type name, use that. */
typedef __INTMAX_TYPE__ lk_intmax_t;
#else
#ifdef __LP64__
typedef long int lk_intmax_t;
#else
typedef long long int lk_intmax_t;
#endif /* __LP64__ */
#endif /* __INTMAX_TYPE__ */
#endif /* _LK_INTMAX_T */
