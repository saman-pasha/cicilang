// mem-initializers over arrays of aggregates with their braces elided, unions, second bases and templates (1.6.196)
#include <cstdio>
#include <string>
union U { int i; double d; int g() const { return i; } }; struct S { int a, b; int f() const { return a * 10 + b; } }; struct E { };  struct V : E { int x, y; };
struct A { S s[2]; U u; S t; const S c; S &r; std::string n; S z = { 7, 8 }; S w{ 9 };
  A(S &q) : s{ { 1, 2 }, { 3 } }, u{ 5 }, t{}, c{ 4, 5 }, r{ q }, n{ "nn" } {} A(S &q, int) : s{ 1, 2, 3, 4 }, u({ 6 }), t({ 1 }), c(S{ 2, 2 }), r(q), n({ 'a', 'b' }), z{ 1 }, w({}) {} };
struct B : V, S { B() : V{ {}, 1, 2 }, S{ 3, 4 } {} B(int k) : V{ E{}, k }, S({ k, k }) {} };
struct C { struct I { int p; int q = 6; }; I i; I j[2]; C() : i{ 1 }, j{ { 2 }, { 3, 4 } } {} };
template <class T, int N> struct Arr { T v[N]; Arr() : v{ { 1, 2 }, { 3, 4 } } {} Arr(T a) : v{ a, a } {} };
int main() { S q{ 6, 6 }; A a(q), b(q, 1); std::printf("%d %d %d %d %d %d %s %d %d\n", a.s[0].f(), a.s[1].f(), a.u.g(), a.t.f(), a.c.f(), a.r.f(), a.n.c_str(), a.z.f(), a.w.f());
  std::printf("%d %d %d %d %d %d %s %d %d\n", b.s[0].f(), b.s[1].f(), b.u.g(), b.t.f(), b.c.f(), b.r.f(), b.n.c_str(), b.z.f(), b.w.f()); B c, d(5); std::printf("%d %d %d %d %d %d\n", c.x, c.y, c.S::f(), d.x, d.y, d.f());
  C e; std::printf("%d %d %d %d %d %d\n", e.i.p, e.i.q, e.j[0].p, e.j[0].q, e.j[1].p, e.j[1].q); Arr<S, 2> f, g(q); std::printf("%d %d %d\n", f.v[1].f(), g.v[0].f(), g.v[1].f()); }
