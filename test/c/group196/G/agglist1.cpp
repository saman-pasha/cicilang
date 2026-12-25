// a member's and a base's braced list over an aggregate class (1.6.196)
#include <cstdio>
struct S { int a, b; int f() const { return a * 10 + b; } };
struct M { S m; M(int k) : m{ k } {} }; struct M1 { S m; M1() : m{} {} }; struct M2 { S m; M2(const S &s) : m{ s } {} M2(const S &s, int) : m(s) {} }; struct M3 { S m; S n; M3() : m{ 1, 2 }, n{ m.a, m.b + 1 } {} };
struct A { S v[2]; int k; A() : v{ { 1, 2 }, { 3, 4 } }, k{ 7 } {} }; struct B : S { B() : S{ 5, 6 } {} }; struct C { const S m; C() : m{ 8, 9 } {} };
template <class T> struct T1 { T m; T1() : m{ 3, 4 } {} };
struct F { int a, b, c, d; int f() { return a; } };
struct N { F m; N() : m{ 9, 8, 7, 6 } {} };
struct N2 { F m; int k; N2(); }; N2::N2() : m{ 9, 8, 7, 6 }, k{ 5 } {}
struct T2 { int a, b; T2(int x, int y) : a(x), b(y) {} };
struct P2 { T2 m; P2() : m(9, 8) {} };
struct O { S m; O(S const &s) : m(s) {} O() : m(S{ 1, 2 }) {} };
template <class... X> struct Q { S m; Q(X... a) : m{ a... } {} };
template <class... X> struct R { T2 m; R(X... a) : m(a...) {} };
struct U { S m; int k; U() :
  m({ 4, 7 }), k(2) {} };
int main() { S s{ 4, 5 }; std::printf("%d %d %d %d\n", M(3).m.f(), M1().m.f(), M2(s).m.f(), M2(s, 1).m.f()); M3 x; A a; B b; C c; T1<S> t; std::printf("%d %d %d %d %d %d %d\n", x.m.f(), x.n.f(), a.v[1].f(), a.k, b.f(), c.m.f(), t.m.f());
  N y; N2 z; std::printf("%d %d %d %d | %d %d %d %d %d\n", y.m.a, y.m.b, y.m.c, y.m.d, z.m.a, z.m.b, z.m.c, z.m.d, z.k);
  std::printf("%d %d %d %d %d %d\n", P2().m.b, O().m.b, O(M2(s).m).m.a, Q<int, int>(3, 4).m.b, R<int, int>(3, 4).m.b, U().m.b); }
