#include <cstdio>
#include <vector>
struct W { long v; W(long x) : v(x + 100) {} W(const char *) : v(-1) {} };
struct A { W w; int k = 4; };
struct B2 { A a; };
struct C2 { B2 b[2]; };
struct P { int a; int b = 7; };
A mk(long x) { return {x}; }
int main() { B2 b = {{"z"}}; B2 b1 = {{3}}; C2 c = {{{{1}}, {{"u"}}}}; A e[2] = {mk(4), A{5, 6}}; std::vector<A> v{{7}, {"p", 8}}; A cp = e[1];
 static B2 sb = {{9}}; static C2 sc = {{{{1}}, {{"u"}}}}; A f[3] = {{1}, e[0], mk(2)};
 printf("%ld %ld %ld %ld %ld %d %ld %d\n", b.a.w.v, b1.a.w.v, c.b[0].a.w.v, c.b[1].a.w.v, e[0].w.v, e[0].k, e[1].w.v, e[1].k);
 printf("%ld %ld %d %ld %ld %ld %ld %ld\n", v[0].w.v, v[1].w.v, v[1].k, cp.w.v, sb.a.w.v, sc.b[1].a.w.v, f[1].w.v, f[2].w.v);
}
