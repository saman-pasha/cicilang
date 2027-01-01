#include <stdio.h>
#include <stdlib.h>
static void *env[5], *env2[5]; static int depth; __attribute__((noinline)) static void deep(int n) { if (n == 0) __builtin_longjmp(env, 1); deep(n - 1); depth++; }
static int run(int k) { volatile int t = 0; if (__builtin_setjmp(env2)) return t + 100; t = k; if (k > 2) __builtin_longjmp(env2, 1); return t; }
__attribute__((noreturn)) static void die(void) { __builtin_longjmp(env, 1); }
int main(void) { volatile int tries = 0; int r = __builtin_setjmp(env); if (r) { tries++; printf("back %d %d\n", r, depth); } if (tries < 3) deep(5); printf("%d %d %d\n", tries, run(1), run(5)); if (tries < 5) die(); return 0; }
