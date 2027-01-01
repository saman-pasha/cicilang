#include <cstdio>
struct A { int a[2]; int b[2][2]; const char *n[2]; double d[2]; A(int k, double x, const char *s) : a{ k, 1 }, b{ { k, 1 }, { 2, k + 1 } }, n{ s, "b" }, d{ x, 2 } {} };
struct B { int a[3]; B(int k) : a{ k } {} }; struct P { char c; int k; }; struct C { P p[2]; C(char c, int k) : p{ { c, k }, { 'z', k * 2 } } {} };
template <class T> struct D { T t[2]; D(T v) : t{ v, v } {} };
int main() { A a(3, 1.5, "a"); B b(4); C c('q', 5); D<int> d(6);
  std::printf("%d %d %d %d %s %s %g %d %d %c %d %c %d %d\n", a.a[0], a.a[1], a.b[0][0], a.b[1][1], a.n[0], a.n[1], a.d[0], b.a[0], b.a[2], c.p[0].c, c.p[0].k, c.p[1].c, c.p[1].k, d.t[1]); return 0; }
