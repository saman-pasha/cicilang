#include <stdio.h>
char b[4] = "abc"; int g(int x) { return x + 1; }
struct P { char *p; int n; }; struct P r[2] = {b, 1, b, 2}; struct P r1[] = {b, 1, b, 2, b, 3}; char *q[2][2] = {b, b, b, b}; char *q1[][2] = {b, b, b, b, b, b};
struct F { int (*f)(int); int n; }; struct F s[] = {g, 1, g, 2, g, 3}; int (*h[][2])(int) = {g, g, g, g}; struct W { struct F f; char *c[2]; int k; } w = {g, 1, b, b, 7};
int main(void) { static struct F ls[] = {g, 1, g, 2}; struct F l2[] = {g, 1, g, 2, g, 5}; struct P lp[2] = {b, 4, b + 1, 5}; char *lq[][2] = {b, b, b, b + 1}; struct W lw = {g, 1, b, b, 8}; int (*lh[2][2])(int) = {g, g, &g, g};
 printf("%zu %zu %zu %zu %zu %zu\n", sizeof r1 / sizeof *r1, sizeof q1, sizeof s, sizeof h, sizeof l2, sizeof lq);
 printf("%d %d %s %s %d %d %d %d %s %d %d %s %d %d\n", r[1].n, r1[2].n, q[1][1], q1[2][1], s[2].n, s[1].f(3), h[1][1](4), w.k, w.c[1], ls[1].n + l2[2].n, lp[1].n, lq[1][1], lw.k, lh[1][1](8)); return 0; }
