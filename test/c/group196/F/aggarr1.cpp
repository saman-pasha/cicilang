#include <cstdio>
struct W { long v; W(long x) : v(x + 100) {} W(const char *) : v(-1) {} };
struct A { W w; int k = 4; };
struct M { A a[2]; int z; };
struct Mk { A a[2] = {{7}, {8}}; int z = 1; Mk() {} };
struct Mi { A a[2]; Mi() : a{{5}, {6, 7}} {} };
int f(const A (&x)[2]) { return x[0].w.v + x[1].k; }
int main() { A d[] = {{3}, {5, 6}}; M m = {{{1}, {2}}, 6}; A g[2][1] = {{{8}}, {{4}}}; static A s[2] = {{1}, {2}}; Mk mk; Mi mi; A *p = new A[2]{{1}, {2}};
 printf("%ld %d %ld %d\n", d[0].w.v, d[0].k, d[1].w.v, d[1].k);
 printf("%ld %d %ld %d\n", m.a[0].w.v, m.a[0].k, m.a[1].w.v, m.a[1].k);
 printf("%ld %d %ld %d\n", g[0][0].w.v, g[0][0].k, g[1][0].w.v, g[1][0].k);
 printf("%ld %d %ld %d\n", s[0].w.v, s[0].k, s[1].w.v, s[1].k);
 printf("%ld %d %ld %d\n", mk.a[0].w.v, mk.a[0].k, mk.a[1].w.v, mk.a[1].k);
 printf("%ld %d %ld %d\n", mi.a[0].w.v, mi.a[0].k, mi.a[1].w.v, mi.a[1].k);
 printf("%ld %d %ld %d\n", p[0].w.v, p[0].k, p[1].w.v, p[1].k);
 delete[] p; printf("%d\n", f({{1}, {2}}));
}
