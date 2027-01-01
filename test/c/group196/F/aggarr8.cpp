#include <cstdio>
struct P { int a; int b = 7; };
struct S { int a, b; int sum() const { return a + b; } };
struct Q { P p; int z; };
struct K { P p[2]; S s; };
P g[] = {1, 2, 3, 4};
S gs[] = {1, 2, 3};
S gm[3] = {1, 2, 3};
int main() { P p[] = {1, 2, 3, 4}; S s[] = {1, 2, 3, 4}; Q q[] = {1, 2, 3, 4}; K k[] = {1, 2, 3, 4, 5, 6, 7}; static S t[] = {1, 2, 3, 4, 5};
 printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof p / sizeof *p, sizeof s / sizeof *s, sizeof q / sizeof *q, sizeof k / sizeof *k, sizeof t / sizeof *t, sizeof g / sizeof *g, sizeof gs / sizeof *gs);
 printf("%d %d %d %d %d %d %d %d %d\n", p[1].b, s[1].sum(), q[1].p.a, k[0].p[1].b, k[1].p[0].b, t[2].sum(), g[1].a, gs[1].sum(), gm[1].a); }
