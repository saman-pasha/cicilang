#include <cstdio>
struct W { long v; W(long x) : v(x + 100) {} };
struct R { W w; int k; };
struct P { int a; int b = 7; };
struct Q { R r; int z = 3; };
R g[] = {1, 2, 3, 4, 5};
int main() { int i = 9; R r[] = {1, i, W(3), 4, {5, 6}}; static R s[] = {1, 2, 3}; P p[] = {1, 2, 3, i}; Q q[] = {1, 2, 3, 4, 5, 6}; P pp[2] = {1};
 printf("%zu %zu %zu %zu %zu\n", sizeof g / sizeof *g, sizeof r / sizeof *r, sizeof s / sizeof *s, sizeof p / sizeof *p, sizeof q / sizeof *q);
 printf("%ld %d %ld %d %ld %d\n", r[0].w.v, r[0].k, r[1].w.v, r[1].k, r[2].w.v, r[2].k);
 printf("%ld %d %ld %d %d %d %d %d\n", g[2].w.v, g[2].k, s[1].w.v, s[1].k, p[1].a, p[1].b, pp[1].a, pp[1].b);
 printf("%ld %d %d %ld %d %d\n", q[0].r.w.v, q[0].r.k, q[0].z, q[1].r.w.v, q[1].r.k, q[1].z); }
