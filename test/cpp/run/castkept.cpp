// what 1.6.66's rules keep, each as clang++ builds it: the casts of a class's value that convert, the casts through a
// typedef, a scoped name and a decltype, the conversions of a pointer to a function, a template's pointer parameters that
// their arguments fit, and the constructors that default-construct a class with a using-declaration of its base's
#include <cstddef>
#include <cstdio>
struct S { int v; };
struct T { int v; operator int() const { return v * 10; } };
struct M { int v; };
struct D : M { int w; };
struct K { K(S s) : v(s.v + 100) {} int v; };
struct E2 { int e; };
struct D2 : E2, M { int w; };
namespace n { struct M2 { int v; }; typedef double DD; }
struct C { typedef double D; typedef int *P; };
typedef int I;
void g() noexcept { std::puts("g"); }
void k() { std::puts("k"); }
int h(void (*f)()) { f(); return 1; }
int hn(void (*f)() noexcept) { f(); return 2; }
int hv(void *p) { return p ? 3 : 4; }
template <class U> int tp(U *u, const int *p) { return *u + *p; }
template <class U> int tq(U *u, M *m) { return *u + m->v; }
struct A { template <class U> int g(U *u, const int *p) { return *u + *p; } };
struct B0 { B0(int x = 4) : v(x) {} int v; };
struct B1 : B0 { using B0::B0; B1(double) : B0(2) {} };
struct B2 { B2() : v(7) {} B2(int x) : v(x) {} int v; };
struct B3 : B2 { using B2::B2; };
struct B4 : B2 { using B2::B2; B4(double) : B2(9) {} };
int main() {
  S s{5}; T t{6}; M m{7}; D d; d.v = 8; d.w = 0;
  std::printf("%d %d\n", static_cast<int>(t), (int)t);
  K kk = K(s);
  std::printf("%d\n", kk.v);
  M m2 = M(m); M m3 = static_cast<M>(d); M m4 = (M)d; d.v = 12; M m6 = M(d);
  std::printf("%d %d %d %d\n", m2.v, m3.v, m4.v, m6.v);
  D2 d2; d2.e = 1; d2.v = 13; d2.w = 2; M m7 = static_cast<M>(d2); M m8 = (M)d2; M m9 = M(d2);
  std::printf("%d %d %d\n", m7.v, m8.v, m9.v);
  n::M2 q = n::M2{3};
  std::printf("%d\n", q.v);
  double x = 2.5;
  std::printf("%d %g %g %g\n", I(x), static_cast<C::D>(3), static_cast<n::DD>(4), static_cast<decltype(x)>(5));
  int iv = 11; C::P pp = &iv;
  std::printf("%d\n", *pp);
  void (*p)() noexcept = g; void (*r)() = p; void (*r2)() = g; void (*r3)() = &k; void (*z)() = nullptr; void (*z0)() = 0; void (*z1)() = NULL;
  void (*p2)() noexcept = &g;
  r(); r2(); r3(); p2();
  std::printf("%d %d %d\n", h(g), h(k), hn(g));
  void *vp = reinterpret_cast<void *>(r3); void (*back)() = reinterpret_cast<void (*)()>(vp); back();
  void (*back2)() = (void (*)())vp; back2();
  std::printf("%d %d %d %d\n", hv(vp), z ? 1 : 0, z0 ? 1 : 0, z1 ? 1 : 0);
  int a = 1, b2 = 2; const int cb = 3;
  std::printf("%d %d %d %d\n", tp(&a, &b2), tp(&a, &cb), tq(&a, &d), tq(&a, &m));
  A aa;
  std::printf("%d\n", aa.g(&a, &b2));
  B1 b1; B3 b3; B4 b4; B4 b5(5);
  std::printf("%d %d %d %d\n", b1.v, b3.v, b4.v, b5.v);
  return 0;
}
