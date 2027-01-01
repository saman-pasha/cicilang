/* ... the flags of the sanitizers: what is left out, what ends the program, what traps, the minimal runtime (1.6.214) */
#include <stdio.h>
#if __has_feature(undefined_behavior_sanitizer)
#define UB 1
#else
#define UB 0
#endif
__attribute__((no_sanitize("undefined"))) int a(int x) { return x + 1; }
__attribute__((no_sanitize("shift"), noinline)) int b(int x) { return (x << 31) + x; }
int d(int x) { return x + 1; }
double e(double x, double y) { return x / y; }
unsigned f(unsigned x) { return x * 3 + 1u; }
unsigned g(unsigned x) { return x << 4; }
int h(int x) { switch (x) { case 1: return 2; default: __builtin_unreachable(); } }
int main(int c, char **v) { printf("%d\n", UB); a(2147483647); b(2147483647); d(2147483647); printf("%g\n", e(c, 0)); f(4294967295u); g(0xF0000000u);
  if (c > 1) h(3); puts("end"); return 0; }
