#include <stdio.h>
#include <stdlib.h>
int g(int c) { if (c) goto in; return 0; for (;;) { in: return 3; } }
int h(int c) { goto in; for (;; c++) { in: return c; } }
int w(int c) { goto in; while (c) { in: return c + 1; } return 0; }
int d(int c) { goto in; do { in: return c + 2; } while (c); return 0; }
/* memory that a nested label's road frees */
int f(int x) { char *p = malloc(3); if (!p) return 0; switch (x) { case 1: { free(p); break; case 2: free(p); p = 0; } break; default: free(p); } return x; }
int e(int x) { char *p = malloc(4); if (!p) return -1; switch (x) { if (0) { case 1: p[0] = 1; } while (x--) { case 5: p[1] = 2; case 6: p[2] = 3; } } free(p); return x; }
int dcl(int x) { switch (x) { int k; case 0: k = 1; return k; { int m; case 1: m = 5; return m + x; } default: k = 9; { int q = 3; case 7: q = 4; return q + 1; } } return -1; }
int nest(int a, int b) { switch (a) { { case 1: switch (b) { { case 1: return 11; } while (1) { case 2: return 12; } default: { return 10; } } } do { case 2: a++; } while (a < 5); { default: return a; } } return 0; }
int rng(int a) { int r = 0; switch (a) { { case 1 ... 3: r = 1; break; } for (r = 5; r < 8; r++) { case 100 ... 900: r += 2; } } return r; }
int main(void) { printf("%d %d %d %d %d\n", g(0), g(1), h(4), w(1), d(2)); printf("%d %d %d\n", f(1), f(2), f(3)); printf("%d %d %d %d\n", e(1), e(5), e(6), e(0));
  printf("%d %d %d %d\n", dcl(0), dcl(1), dcl(7), dcl(3)); printf("%d %d %d %d %d\n", nest(1, 1), nest(1, 2), nest(1, 3), nest(2, 0), nest(9, 9)); printf("%d %d %d %d\n", rng(2), rng(50), rng(100), rng(901)); return 0; }
