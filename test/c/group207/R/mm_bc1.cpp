// braced arguments beside templates, and of constructors: each choice
#include <cstdio>
struct S { int a; S() : a(0) {} S(int x) : a(x) {} };
struct P { int x, y; };
struct B { int b; };
int f(int, int &&) { return 1; }
template <class U> int f(const P &, const U *) { return 2; }
int g(double) { return 1; }
template <class T> int g(T *, int = 0) { return 2; }
template <class T> int g(const S &, T) { return 3; }
int h(P) { return 1; }
template <class T> int h(T) { return 2; }
template <class T> int q(T, P) { return 1; }
template <class T> int q(T *, P) { return 2; }
struct K1 { int w; K1(int) : w(1) {} K1(P) : w(2) {} };
struct K2 { int w; K2(double, int &&) : w(1) {} K2(char, short) : w(2) {} };
struct K3 { int w; template <class T> K3(T *, int) : w(1) {} K3(P, int) : w(2) {} K3(B &, int) : w(3) {} };
struct K4 { int w; K4(S, long) : w(1) {} template <class T> K4(S, T) : w(2) {} K4(int, long) : w(3) {} };
struct K5 { int w; explicit K5(const P &) : w(1) {} };
struct M { static int f(int &&) { return 1; } template <class T> static int f(const T *) { return 3; } static int f(S) { return 4; }
  int g(P, int) { return 1; } template <class T> int g(P, T) { return 2; } int g(int, int) { return 3; } };
struct Q { K1 k; K5 l; Q() : k({1, 2}), l({3, 4}) {} };
int main() {
  int i = 4; long l = 5; M m;
  printf("%d %d %d\n", f({1}, 2), f({1, 2}, &i), g({1}));
  printf("%d %d %d\n", g({}, 1), g({2}, l), h({1, 2}));
  printf("%d %d\n", K1({1, 2}).w, K1({3}).w);
  K2 k2({1}, 3); printf("%d\n", k2.w);
  K3 k3({1, 2}, 1); printf("%d\n", k3.w);
  K4 k4({}, 1L), k5({}, l); printf("%d %d %d\n", k4.w, k5.w, K4({}, 4L).w);
  K5 *p = new K5({1, 2}); printf("%d\n", p->w); delete p;
  printf("%d %d %d\n", M::f({}), M::f({3}), M::f({i}));
  printf("%d %d %d\n", m.g({1, 2}, 3), m.g({1, 2}, l), m.g({1}, 3));
  printf("%d %d\n", q(i, {1, 2}), q(&i, {1, 2}));
  Q q9; printf("%d %d\n", q9.k.w, q9.l.w);
}
