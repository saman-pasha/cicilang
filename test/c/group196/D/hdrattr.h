#ifndef HDRATTR_H
#define HDRATTR_H
#include "hdrattr2.h"
int f(void) __attribute__((foo));
#define ATTR __attribute__((bar))
int g(void) ATTR;
#if 0
int h(void) __attribute__((baz));
#endif
struct __attribute__((unsed)) S { int a; };
static inline int k(int x) { int y __attribute__((zork)) = x; return y == 256; }
#endif
