#include <cstdarg>
#include <cstdio>
struct B { int b; }; struct C1 { int v; C1(int x) : v(x) {} }; struct S { int s; S(int x) : s(x) {} };
struct K1 { int w, z = 0; K1(int *, long) : w(1) {} template <class T> K1(T &&t, ...) : w(4) { va_list ap; va_start(ap, t); z = va_arg(ap, int) + va_arg(ap, int); va_end(ap); } };
struct K2 { int w; template <class T> K2(T &, bool) : w(1) {} K2(void *, const int &&) : w(2) {} };
struct K3 { int w; template <class T> K3(const T &) : w(1) {} template <class T> K3(const T *) : w(3) {} };
struct K4 { static int f(C1, const B &) { return 1; } static int f(const S &, const void *) { return 4; } int g(C1, const B &) { return 1; } int g(const S &, const void *) { return 4; } };
template <class T> int k(const T &) { return 1; } template <class T> int k(const T *) { return 3; }
template <class T, int N> int q(T (&)[N]) { return N; } template <class T> int q(T, int = 0) { return 20; }
struct K5 { int k; K5(const char *) : k(2) {} K5(bool) : k(9) {} template <class T, int N> K5(T (&)[N]) : k(N) {} template <class T> K5(T, int = 0) : k(4) {} };
int main() {
  int ar[3], i = 1, y = 2; const int cr[2] = {1, 2}, z = 3, w = 4; long l = 5; K4 c;
  K1 a(1L, 2, 3), b(l, 4, 5);
  printf("%d %d %d %d\n", a.w, a.z, b.w, b.z);
  printf("%d %d %d %d\n", K2(ar, i + 1L).w, K3(ar).w, K4::f(1L, {}), c.g(1L, {}));
  printf("%d %d %d %d\n", k(ar), k(cr), q(ar), q(i));
  K5 d(ar); auto &r = y ? z : w; const S s1{1}, s2{2}; auto &s = y ? s1 : s2; auto &t = y ? cr[0] : z;
  printf("%d %d %d %d\n", d.k, r, s.s, t);
}
