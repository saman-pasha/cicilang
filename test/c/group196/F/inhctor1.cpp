#include <cstdio>
struct T { int v; T(int x) : v(x) {} T(const T &o) : v(o.v) { printf("copy "); } T(T &&o) : v(o.v) { printf("move "); } T &operator=(const T &) = delete; };
struct M { int v; M(int x) : v(x) {} M(M &&o) : v(o.v) { o.v = 0; } M(const M &) = delete; };
template <class X> struct R { typedef X type; }; template <class X> struct R<X &> { typedef X type; };
template <class X> X &&fwd(typename R<X>::type &x) { return static_cast<X &&>(x); }
struct tag {};
struct A { int k; A(T t) : k(t.v) { printf("val "); } A(tag, T &&t) : k(t.v) { T u(fwd<T>(t)); printf("rv "); } A(tag, const T &t) : k(t.v) { T u(t); printf("cl "); }
  A(int a, double d, const char *s) : k(a) { printf("%d %g %s ", a, d, s); } A(M &&m) : k(0) { M n(static_cast<M &&>(m)); k = n.v; } A(int &r, int) : k(r) { r = 9; } };
struct B : A { using A::A; };
struct C : B { using B::B; };
template <class X> struct P { X x; int n; template <class... Y> P(int k, Y &&...y) : x(fwd<Y>(y)...), n(k) {} template <class Z> P(Z *z, X y) : x(fwd<X>(y)), n(*z) {} template <class Z> P(tag, Z z, X &&y) : x(fwd<X>(y)), n(z.v) {} };
template <class X> struct Q : P<X> { using P<X>::P; };
struct S : Q<T> { using Q<T>::Q; };
struct U : Q<M> { using Q<M>::Q; };
int main() {
  T t(3); int i = 4;
  C a(tag(), T(5)); printf("%d\n", a.k); C b(tag(), t); printf("%d\n", b.k); C c(1, 2.5, "x"); printf("%d\n", c.k);
  C d(M(8)); printf("%d\n", d.k); C e(i, 0); printf("%d %d\n", e.k, i);
  S f(1, T(6)); printf("%d %d\n", f.x.v, f.n); S g(2, t); printf("%d %d\n", g.x.v, g.n); U h(3, M(7)); printf("%d %d\n", h.x.v, h.n);
  S j(tag(), M(2), T(9)); printf("%d %d\n", j.x.v, j.n);
}
