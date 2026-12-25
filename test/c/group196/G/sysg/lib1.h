#ifndef LIB1_H
#define LIB1_H
#ifndef LIB_WIDTH
#error LIB_WIDTH must be defined before including lib1.h.
#endif
#ifndef LIB_API
#define LIB_API
#endif
#define LIB_CAT_(a, b) a##b
#define LIB_CAT(a, b) LIB_CAT_(a, b)
LIB_API int LIB_CAT(lib_get_, LIB_WIDTH)(int x);
#include <lib1in.h>
#ifdef LIB_IMPLEMENTATION
#undef LIB_IMPLEMENTATION
LIB_API int LIB_CAT(lib_get_, LIB_WIDTH)(int x) { return x + LIB_WIDTH; }
#endif
#endif
