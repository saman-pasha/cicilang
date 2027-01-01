#include <cstdio>
struct W { long v; W(long x) : v(x + 100) {} };
struct R { W w; int k; };
struct Q { R r; int z = 3; };
struct Plain { int a, b; };
struct Cv { operator Plain() const { return {8, 9}; } operator R() const { return {W(1), 2}; } };
struct H { Plain p; int z; };
int main() { Q q = {W(1), 2, 3}; Q q2 = {R{W(5), 6}, 7}; Cv c; H h = {c, 4}; Q q3 = {c, 5}; H h2 = {1, 2, 3}; R rr[1] = {c};
 printf("%ld %d %d %ld %d %d %d %d %ld %d %d\n", q.r.w.v, q.r.k, q.z, q2.r.w.v, q2.z, h.p.a, h.p.b, h.z, q3.r.w.v, q3.z, h2.p.b); printf("%ld\n", rr[0].w.v); }
