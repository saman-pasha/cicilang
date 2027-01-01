#include <cstdio>
struct W { long v; W(long x) : v(x) {} W(const char *) : v(-1) {} };
struct A { W w; int k = 4; };
struct M { A a[2]; int z; };
int main() { A d[] = {{3}, {"z"}}; A e[2] = {{"y"}, {5}}; A f = {"q"}; M m = {{{"a"}, {2}}, 6}; A g[2][1] = {{{"p"}}, {{4}}}; W h[2] = {"r", 3};
 printf("%ld %ld %ld %ld %ld %ld %ld %d\n", d[1].w.v, e[0].w.v, f.w.v, m.a[0].w.v, g[0][0].w.v, h[0].v, m.a[1].w.v, m.a[1].k); }
