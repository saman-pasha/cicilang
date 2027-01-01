#include <cstdio>
struct A { int a; A(int k) : a(k) {} A(int k, int j) : a(k * j) {} };
struct B { int b = 5; B() {} B(const char *) : b(6) {} };
struct M1 : A, B { using A::A; int z = 9; };
struct M2 : A, B { using A::A; using B::B; M2() : A(1) {} M2(const char *s) : A(2), B(s) {} };
struct M3 : B, A { using A::A; };
template <class T, class U> struct M4 : T, U { using T::T; };
template <class T, class U> struct M5 : T, U { using U::U; };
struct E0 {};
struct M6 : E0, A { using A::A; int q; };
template <class... Ts> struct V : Ts... { using Ts::Ts...; int v = 3; };
struct C1 { int c = 0; C1() {} C1(int k) : c(k) {} };
struct C2 { int d = 0; C2() {} C2(const char *) : d(8) {} };
int main() {
    M1 a(3); M1 b(3, 4); M2 c; M2 d("x"); M2 e(7); M3 f(4); M4<A, B> g(5); M5<B, A> h(6); M6 i(7);
    printf("%d %d %d | %d %d\n", a.a, a.b, a.z, b.a, b.b);
    printf("%d %d | %d %d | %d %d\n", c.a, c.b, d.a, d.b, e.a, e.b);
    printf("%d %d | %d %d | %d %d | %d\n", f.a, f.b, g.a, g.b, h.a, h.b, i.a);
    V<C1, C2> p(4), q("k"), r; printf("%d %d %d | %d %d | %d %d\n", p.c, p.d, p.v, q.c, q.d, r.c, r.d);
    V<C1> s(2); printf("%d %d\n", s.c, s.v);
}
