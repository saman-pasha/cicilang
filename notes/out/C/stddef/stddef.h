/* cicilang's own <stddef.h>, for LP64 targets: the compiler's header, not a library's. A request of one piece, glibc's
   `#define __need_size_t' before `#include <stddef.h>', is answered by that piece alone and cleared (1.6.214, as clang's
   header has it): answered by the whole, <stdio.h> declared ptrdiff_t and max_align_t and defined offsetof, so that a
   program's own ones of these names were refused or had a word, and a use with no <stddef.h> built */
#if !defined(__need_ptrdiff_t) && !defined(__need_size_t) && !defined(__need_rsize_t) && !defined(__need_wchar_t) && !defined(__need_NULL) && !defined(__need_nullptr_t) && !defined(__need_unreachable) && !defined(__need_max_align_t) && !defined(__need_offsetof) && !defined(__need_wint_t)
#define __need_ptrdiff_t
#define __need_size_t
#if defined(__STDC_WANT_LIB_EXT1__) && __STDC_WANT_LIB_EXT1__ >= 1
#define __need_rsize_t
#endif
#define __need_wchar_t
#ifndef _CICILANG_STDDEF_H
#define __need_NULL
#endif
#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L
#define __need_nullptr_t
#define __need_unreachable
#endif
#if defined(__cplusplus) || (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L)   /* C11's own */
#define __need_max_align_t
#endif
#define __need_offsetof
#define _CICILANG_STDDEF_H
#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L
#define __STDC_VERSION_STDDEF_H__ 202311L
#endif
#endif
#ifdef __need_ptrdiff_t
#ifndef _PTRDIFF_T
#define _PTRDIFF_T
typedef long ptrdiff_t;
#endif
#undef __need_ptrdiff_t
#endif
#ifdef __need_size_t
#ifndef _SIZE_T
#define _SIZE_T
typedef unsigned long size_t;
#endif
#undef __need_size_t
#endif
#ifdef __need_rsize_t
#ifndef _RSIZE_T
#define _RSIZE_T
typedef unsigned long rsize_t;
#endif
#undef __need_rsize_t
#endif
#ifdef __need_wchar_t
#ifndef __cplusplus
#ifndef _WCHAR_T
#define _WCHAR_T
typedef __WCHAR_TYPE__ wchar_t;   /* the target's: an int, and on aarch64 Linux an unsigned int (1.6.181) */
#endif
#endif
#undef __need_wchar_t
#endif
/* NULL is defined again at each request of it, whatever the program did to it (1.6.196) */
#ifdef __need_NULL
#undef NULL
#ifdef __cplusplus
#define NULL __null   /* C++'s, as clang's header gives it: no written `(void *)0', which C++ takes for no null pointer constant */
#else
#define NULL ((void*)0)   /* clang's spelling, token for token: a program's own #define of the same is no redefinition (1.6.167) */
#endif
#undef __need_NULL
#endif
/* C23: nullptr's own type, and unreachable() -- the store keys a C23 read apart from the C17 one */
#ifdef __need_nullptr_t
#if !defined(_NULLPTR_T) && !defined(__cplusplus) && defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L
#define _NULLPTR_T
typedef typeof(nullptr) nullptr_t;
#endif
#undef __need_nullptr_t
#endif
#ifdef __need_unreachable
#if !defined(__cplusplus) && !defined(unreachable)
#define unreachable() __builtin_unreachable()
#endif
#undef __need_unreachable
#endif
#ifdef __need_max_align_t
#ifndef __CLANG_MAX_ALIGN_T_DEFINED
#define __CLANG_MAX_ALIGN_T_DEFINED
#ifdef __APPLE__
typedef long double max_align_t;
#else   /* GCC's and clang's struct, 32 bytes (1.6.196): a long double had another size, and its overloads were long double's */
typedef struct {
  long long __clang_max_align_nonce1 __attribute__((__aligned__(__alignof__(long long))));
  long double __clang_max_align_nonce2 __attribute__((__aligned__(__alignof__(long double))));
} max_align_t;
#endif
#endif
#undef __need_max_align_t
#endif
#ifdef __need_offsetof
#ifndef offsetof
#define offsetof(t, m) __builtin_offsetof(t, m)
#endif
#undef __need_offsetof
#endif
#ifdef __need_wint_t
#ifndef _WINT_T
#define _WINT_T
typedef __WINT_TYPE__ wint_t;
#endif
#undef __need_wint_t
#endif
