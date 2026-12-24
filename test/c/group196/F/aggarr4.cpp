#include <cstdio>
struct W { long v; W(long x) : v(x) {} W(const char *) : v(-1) {} };
struct A { W w; int k = 4; };
A ga[2] = {{3}, {"x", 5}};
struct M { A a[2]; int z; };
M gm = {{{"a"}, {2}}, 6};
int main() { static A sa[2] = {{"q"}, {2, 8}}; printf("%d %d %ld %ld %d %ld %d\n", ga[0].k, ga[1].k, ga[1].w.v, gm.a[0].w.v, gm.a[1].k, sa[0].w.v, sa[0].k); }
