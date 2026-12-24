#include <cstdio>
struct V { int a = 1; virtual int f() const { return 10; } virtual ~V() {} };
struct W : V { int f() const override { return 11; } };
struct H { V &v; V *p; V o; int g() { return v.f(); } };
struct P0 { int z = 5; virtual ~P0() {} };
struct M : P0, V { int f() const override { return 12; } };
struct H2 { M &m; M o; };
int main() { W w; H h{w, &w, V()}; M m; H2 k{m, M()}; std::printf("%d %d %d %d %d %d\n", h.v.f(), h.g(), h.p->f(), h.o.f(), k.m.f(), k.o.f()); H &r = h; std::printf("%d %d\n", r.v.f(), r.o.f()); return 0; }
