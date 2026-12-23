#include <stdio.h>
int f(int x) { __attribute__((assume(x > 0))); return x / 2; }
int g(int x) { switch (x) { case 1: x++; __attribute__((fallthrough)); case 2: x++; } return x; }
int h(int x) { __attribute__((noinline)) f(x); __attribute__((nomerge)) f(x); if (x) __attribute__((nomerge)) { f(x); } return x; }
int k(int x) { __attribute__((unused)) int y = 2; __attribute__((nomerge)) x += f(x) + y; __attribute__((opencl_unroll_hint(4))) for (int i = 0; i < 4; i++) x++; __attribute__((unused)) out: return x; }
int main(void) { printf("%d %d %d %d\n", f(4), g(1), h(2), k(3)); return 0; }
