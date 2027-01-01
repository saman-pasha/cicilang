/* cicilang's own <stddef.h>, for LP64 targets: the compiler's header, not a library's */
/* A request of a piece, glibc's `#define __need_size_t' before `#include <stddef.h>', is answered by that piece in C, as clang's header answers it (1.6.214):
   <stdio.h> and <string.h> declared wchar_t, ptrdiff_t, max_align_t and offsetof too, and a program that names one with no header of it built */
#if !defined(__cplusplus) && (defined(__need_size_t) || defined(__need_wchar_t) || defined(__need_NULL) || defined(__need_ptrdiff_t) || defined(__need_max_align_t) || defined(__need_offsetof) || defined(__need_wint_t))
#ifdef __need_size_t
typedef unsigned long size_t;
#endif
#ifdef __need_wchar_t
typedef __WCHAR_TYPE__ wchar_t;
#endif
#ifdef __need_ptrdiff_t
typedef long ptrdiff_t;
#endif
#ifdef __need_wint_t
typedef unsigned int wint_t;
#endif
#ifdef __need_offsetof
#define offsetof(t, m) __builtin_offsetof(t, m)
#endif
#ifdef __need_NULL
#undef NULL
#define NULL ((void*)0)
#endif
#else
#ifndef _CICILANG_STDDEF_H
#define _CICILANG_STDDEF_H
typedef unsigned long size_t;
typedef long ptrdiff_t;
#ifndef __cplusplus
typedef __WCHAR_TYPE__ wchar_t;   /* the target's: an int, and on aarch64 Linux an unsigned int (1.6.181) */
#endif
#ifdef __APPLE__
typedef long double max_align_t;
#else   /* GCC's and clang's struct, 32 bytes (1.6.196): a long double had another size, and its overloads were long double's */
typedef struct {
  long long __clang_max_align_nonce1 __attribute__((__aligned__(__alignof__(long long))));
  long double __clang_max_align_nonce2 __attribute__((__aligned__(__alignof__(long double))));
} max_align_t;
#endif
#define offsetof(t, m) __builtin_offsetof(t, m)
/* C23: nullptr's own type, and unreachable() -- the store keys a C23 read apart from the C17 one */
#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L
typedef typeof(nullptr) nullptr_t;
#define unreachable() __builtin_unreachable()
#define __STDC_VERSION_STDDEF_H__ 202311L
#endif
#endif
/* NULL is defined again at each inclusion, as clang's header defines it, whatever the program did to it (1.6.196) */
#undef NULL
#ifdef __cplusplus
#define NULL __null   /* C++'s, as clang's header gives it: no written `(void *)0', which C++ takes for no null pointer constant */
#else
#define NULL ((void*)0)   /* clang's spelling, token for token: a program's own #define of the same is no redefinition (1.6.167) */
#endif
#endif
/* A request of one piece (glibc's `#define __need_size_t' before `#include <stddef.h>') is answered by the whole header
   and cleared on every inclusion, as clang's header clears it (0.179): left defined, it made every later inclusion one
   more request, and libc++'s <stddef.h> answers a request by `#include_next' alone -- so at C++23, whose headers include
   <cstddef> after a C header, ::nullptr_t was never declared and <cstddef> stopped at its #error. */
#undef __need_ptrdiff_t
#undef __need_size_t
#undef __need_rsize_t
#undef __need_wchar_t
#undef __need_NULL
#undef __need_nullptr_t
#undef __need_unreachable
#undef __need_max_align_t
#undef __need_offsetof
#undef __need_wint_t
