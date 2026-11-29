// what 1.6.67's rule of a block's typedef keeps, each as clang++ builds it: a block's typedef and alias used as a type, in
// a cast, in sizeof, in new, as a template's argument beside its target, in a lambda's parameter and body, in a template's
// instances, of a local class and of a pointer to a function, an inner block's typedef of the name, and a decltype's; a block's
// typedef of a library's class and of a template's instance, a program class's functional cast through one, and the calls of
// objects whose class has an operator() of its base's, a member template's or a generic closure's
#include <cstdio>
#include <exception>
#include <vector>
struct S { int v; static int k() { return 40; } int get() const { return v + 1; } };
int sum(const std::vector<int *> &v) { int s = 0; for (int *p : v) s += *p; return s; }
int twice(int x) { return 2 * x; }
struct Bc { int operator()(int x) const { return x + 1; } };
struct Dc : Bc {};
struct Mc { template <class T> T operator()(T x) const { return x; } };
struct Kc { int v; Kc(int x) : v(x) {} };
template <class T> T first(T a) { typedef T *TP; TP p = &a; using TR = T &; TR r = *p; return r; }
int main() {
  typedef int *IP; using L = long; typedef S SS; typedef const int CI; typedef int A3[3];
  int x = 4, y = 5; IP p = &x; L l = 5; SS s{6}; CI c = 7; A3 a = {1, 2, 3};
  std::printf("%d %ld %d %d %d %zu %zu\n", *p, l, s.v, c, a[2], sizeof(IP), sizeof(A3));
  typedef int I; double d = 2.5;
  std::printf("%d %d %ld %d\n", I(d), static_cast<I>(d), (L)d, SS::k());
  std::vector<IP> v; v.push_back(&x); v.push_back(&y);
  std::printf("%d %zu\n", sum(v), v.size());
  IP q = new int(9); std::printf("%d\n", *q); delete q;
  IP arr = new int[3]{1, 2, 3}; std::printf("%d\n", arr[1]); delete[] arr;
  SS *sp = new SS{8}; std::printf("%d %d\n", sp->v, sp->get()); delete sp;
  auto f = [](IP r) { return *r + 1; };
  std::printf("%d\n", f(p));
  auto g = []() { typedef double D; D e = 1.5; return e * 2; };
  std::printf("%g\n", g());
  { typedef double IP; IP e = 1.25; std::printf("%g\n", e); }
  IP p2 = p; std::printf("%d\n", *p2);
  struct Lc { int w; int dbl() const { return 2 * w; } };
  typedef Lc LL; LL lc{11}; std::printf("%d %d\n", lc.w, lc.dbl());
  typedef int (*F)(int); F fp = twice; using G = int (*)(int); G gp = &twice;
  std::printf("%d %d\n", fp(3), gp(4));
  typedef decltype(x) DX; DX dx = 12; std::printf("%d\n", dx);
  std::printf("%d %g\n", first(13), first(1.75));
  for (IP it = a; it != a + 3; ++it) std::printf("%d ", *it);
  std::printf("\n");
  typedef SS &SR; SR sr = s; sr.v = 14; std::printf("%d\n", s.v);
  typedef unsigned long UL; UL u = 15; std::printf("%lu\n", u);
  typedef std::exception E; try { throw E(); } catch (E &e) { std::printf("%s\n", e.what()); }
  using VI = std::vector<int>; VI vi(3, 4); std::printf("%zu %d\n", vi.size(), vi[1]);
  typedef Kc KK; KK k = KK(16); using KT = Kc; KT kt(KT(17)); std::printf("%d %d\n", k.v, kt.v);
  Dc dc; Mc mc; auto gl = [](auto z) { return z + 1; };
  std::printf("%d %d %d\n", dc(17), mc(19), gl(19));
  return 0;
}
