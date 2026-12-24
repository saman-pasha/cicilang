#include <cstdio>
struct A { int v; unsigned long self; A(int x) : v(x), self((unsigned long)this) { std::printf("+%d ", v); } A(const A &o) : v(o.v), self((unsigned long)this) { std::printf("c%d ", v); } A &operator=(const A &o) { v = o.v; std::printf("=%d ", v); return *this; } ~A() { std::printf("-%d%s ", v, self == (unsigned long)this ? "" : "!"); } }; struct Cv { int k; operator A() const { return A(k + 1); } }; struct Cl { A a; operator const A &() const { return a; } }; struct Ct { int k; operator int() const { return k; } };
namespace b1 {
struct H { A a; H(Cv c) : a(c) {} H(Cv c, int) : a{c} {} }; int run() { H h(Cv{4}); H g(Cv{5}, 1); std::printf("| %d %d |", h.a.v, g.a.v); std::printf("\n"); return 0; }
}
namespace b2 {
Cv gc{8}; struct H { A a = gc; A b{gc}; H() {} }; int run() { H h; std::printf("| %d %d |", h.a.v, h.b.v); std::printf("\n"); return 0; }
}
namespace b3 {
struct H { A a; H(const Cl &c) : a(c) {} H(Ct c) : a(c) {} }; int run() { Cl l{A(3)}; H h(l); H g(Ct{6}); std::printf("| %d %d |", h.a.v, g.a.v); std::printf("\n"); return 0; }
}
namespace b4 {
struct Ag { A a; int k; }; int run() { Cv c{1}; Ag g{c, 2}; Ag h = {c, 3}; A arr[2] = {c, Cv{2}}; std::printf("| %d %d %d |", g.a.v, h.a.v, arr[1].v); std::printf("\n"); return 0; }
}
namespace b5 {
int run() { Cv c{1}; A a(c); A b{c}; A d = c; A *p = new A(c); std::printf("| %d %d %d %d |", a.v, b.v, d.v, p->v); delete p; static A s = c; static A t(c); std::printf("%d %d\n", s.v, t.v); a = c; std::printf("\n"); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); return 0; }
