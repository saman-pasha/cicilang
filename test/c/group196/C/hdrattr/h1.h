#ifndef H1_H
#define H1_H
#define COLD __attribute__((cold))
#include "h2.h"
__attribute__((unsed)) int h1x;
int h1y COLD;
struct __attribute__((noinline)) h1s { int a; };
#if 0
__attribute__((cold)) int no1;
#elif defined(NOPE)
__attribute__((cold)) int no2;
#else
[[gnu::cold]] int h1z;
#endif
static inline int h1g(int a) { __attribute__((unsed)) int l = a; return l; }
int h1f(int) __attribute__((cold)); int h1f(int) __attribute__((minsize));
#endif
