// a mem-initializer's braces over a class with an initializer-list constructor: a member, a base, a virtual base, a delegating one,
// a template's pack, an alias of the base, a class with none, an empty list, names of members and parameters among the items
#include <cstdio>
#include <initializer_list>
struct L { int n; L() : n(-1) {} L(int a) : n(100 + a) {} L(int a, int b) : n(200 + a + b) {} L(std::initializer_list<int> l) : n(0) { for (int i : l) n = n * 10 + i; } };
struct K { int n; K(int a) : n(100 + a) {} K(int a, int b) : n(200 + a + b) {} };
struct A { int k; L x, y, z, e; K p, q; A(int m) : k{m}, x{k}, y{k, m + 1}, z(k, m), e{}, p{k}, q{k, 1} {} };
struct B : L { B() : L{1, 2} {} };
struct C : virtual L { C() : L{3} {} };
struct D : L { using Base = L; D() : Base{4, 5, 6} {} };
struct E { int s; E(std::initializer_list<int> l) : s((int)l.size()) {} E(int a, int b) : E{a, b, 7} {} E() : E{1} {} E(const char *) : s(50) {} E(char c, int) : E(3, 4) { s += c; } };
template <class... T> struct P { L v; P(T... t) : v{t...} {} };
template <class V, class T> struct Q : L { V v; Q(T a, T b) : L{a, b}, v{b, a, b} {} };
struct F { L a[2]; F() : a{{1, 2}, {3}} {} };
int main() {
    A a(3); B b; C c; D d; E e1(1, 2), e2, e3("x"), e4('a', 1); P<int> p1(5); P<int, int> p2(5, 6); P<> p0; Q<L, int> q(1, 2); F f;
    std::printf("%d %d %d %d %d %d %d\n", a.x.n, a.y.n, a.z.n, a.e.n, a.p.n, a.q.n, a.k);
    std::printf("%d %d %d %d %d %d %d\n", b.n, c.n, d.n, e1.s, e2.s, e3.s, e4.s);
    std::printf("%d %d\n", q.n, q.v.n); std::printf("%d %d %d %d %d\n", p1.v.n, p2.v.n, p0.v.n, f.a[0].n, f.a[1].n);
    return 0;
}
