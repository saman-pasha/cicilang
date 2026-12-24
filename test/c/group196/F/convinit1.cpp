#include <cstdio>
struct A { int v; A(int x) : v(x) { std::printf("i "); } A(const A &o) : v(o.v) { std::printf("c "); } }; struct Cv { int k; operator A() const { return A(k + 1); } }; struct Ci { int k; operator int() const { return k; } }; struct Cl { operator const A &() const { static A a(77); return a; } }; struct D : A { D() : A(5) {} }; struct Hold { A a; Hold(Cv c) : a(c) {} }; struct P { int v; }; struct Cp { operator P() const { return P{8}; } };
namespace b1 {
int run() { Cv c{9}; A a5(c); A a6{c}; A a4 = c; const A &r = c; A *p = new A(c); std::printf("%d %d %d %d %d\n", a5.v, a6.v, a4.v, r.v, p->v); delete p; return 0; }
}
namespace b2 {
int run() { Cv c{9}; std::printf("%d %d %d\n", A(c).v, static_cast<A>(c).v, ((A)c).v); Hold h(c); A z = A{c}; std::printf("%d %d\n", h.a.v, z.v); A *q = new A{c}; std::printf("%d\n", q->v); delete q; return 0; }
}
namespace b3 {
int run() { Ci c{9}; A a(c); A b{c}; Cl l; A d(l); A e = l; std::printf("%d %d %d %d\n", a.v, b.v, d.v, e.v); return 0; }
}
namespace b4 {
int run() { D d; A a(d); A b{d}; A c = d; std::printf("%d %d %d\n", a.v, b.v, c.v); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); return 0; }
