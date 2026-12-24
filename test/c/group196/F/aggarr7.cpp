#include <cstdio>
struct W { long v; W(long x) : v(x) {} };
struct A { W w; int k = 4; };
A e[2] = {1, 2, 3, 4};
struct R { W w; int k; };
R r[2] = {1, 2, 3, 4};
R r2[2] = {{1, 2}, 3, 4};
int main() { printf("%ld %d %ld %d %ld %d %ld\n", e[0].w.v, e[0].k, e[1].w.v, e[1].k, r[1].w.v, r[1].k, r2[1].w.v); }
