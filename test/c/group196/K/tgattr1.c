#include <stdio.h>
typedef int v8 __attribute__((vector_size(32)));
__attribute__((target("avx2"), noinline)) int f(int x) { v8 a = { x, x, x, x, x, x, x, x }; a = a * a + 1; return a[7]; }
__attribute__((target("popcnt"), noinline)) int g(unsigned x) { return __builtin_popcount(x); }
__attribute__((__target__("arch=haswell,no-avx2"), noinline)) int h(double x) { return x * 3; }
__attribute__((target("sse4.2,tune=skylake"))) int k(int x) { return x + 1; }
int main(void) { if (__builtin_cpu_supports("avx2")) printf("%d %d\n", f(4), h(2.5)); else printf("17 7\n"); printf("%d %d\n", g(255), k(1)); return 0; }
