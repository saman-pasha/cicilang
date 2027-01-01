#include <cstdio>
struct S { int s; S(int x) : s(x) {} }; struct D : S { D() : S(1) {} };
int a(S, int) { return 1; } int a(...) { return 2; }
int b(const S &, ...) { return 1; } int b(S &, int) { return 2; } int b(double, ...) { return 3; }
int c(long, int) { return 1; } int c(int, ...) { return 2; } int c(int, int, int) { return 3; }
template <class T> int d(T) { return 1; } int d(...) { return 2; }
template <class T> int e(T *, int) { return 1; } int e(void *, ...) { return 2; }
int f(const char *, ...) { return 1; } int f(int, const char *, ...) { return 2; }
struct M { int m(long, int) const { return 1; } int m(int, ...) const { return 2; } int m(int, int) const { return 3; }
  static int n(S, ...) { return 4; } static int n(int, long) { return 5; } template <class T> int o(T, int) { return 6; } int o(int, ...) { return 7; } };
struct K { int k; K(int, ...) : k(1) {} K(long, int) : k(2) {} K(const K &o) : k(o.k) {} };
int main() { S s(2); const S cs(3); D x; M m; const M cm; long l = 4; int i = 5;
  printf("%d %d %d %d\n", a(s, 1), a(1, 1), a(l, l), a(s, "x"));
  printf("%d %d %d %d\n", b(s, 1), b(cs, 1), b(x, 1), b(2.5, 1));
  printf("%d %d %d\n", c(l, 1), c(1, 2, 3), c(i, 2, 3, 4));
  printf("%d %d %d\n", d(1), e(&i, 1), e(&i, "x"));
  printf("%d %d %d\n", f("a", 1), f(1, "a"), f("%d", i));
  printf("%d %d %d %d %d\n", m.m(l, 1), m.m(i, 1), m.m(i, "x"), M::n(s, 1), M::n(1, 2));
  printf("%d %d %d\n", m.o(1, 2), m.o(l, 2), m.o(1, "x"));
  K k(l, 1), k1(1, "x"), k2(1, 2, 3), k3(k); printf("%d %d %d %d\n", k.k, k1.k, k2.k, k3.k); }
