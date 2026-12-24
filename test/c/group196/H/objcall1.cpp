#include <cstdio>
struct F { int operator()() { return 1; } int operator()() const { return 2; } int operator()(int x) const { return x; } };
typedef const F CF; using CG = const F;
struct Pad { int z = 9; };
struct K { int k = 7; int operator()() const { return k; } int operator()(int a) { return k + a; } };
struct D : Pad, K {};
struct V { virtual int operator()() const { return 10; } virtual ~V() {} };
struct W : V { int operator()() const override { return 11; } };
struct Q { F f; mutable F m; const F c{}; F &r; F *p; F a[2]; const F *cp; CF tc{}; D d; V &v;
  Q(F &x, V &y) : r(x), p(&x), cp(&x), v(y) {}
  int s() const { return f() * 100000 + m() * 10000 + c() * 1000 + r() * 100 + (*p)() * 10 + a[1](); }
  int t() { return f() * 100000 + m() * 10000 + c() * 1000 + r() * 100 + (*cp)() * 10 + a[1](); }
  int u() const { return tc() * 1000 + d() * 10 + v(); }
  int w() { return tc() + d(5) + this->f() * 100; }
  int x() const { return this->f() * 100 + this->c() * 10 + this->m(); }
  int l() const { auto g = [this] { return f(); }; return g(); }
  int l2() { auto g = [this] { return f(); }; return g(); } };
struct B1 { F f; }; struct D1 : Pad, B1 { int g() const { return f(); } int h() { return f(); } };
struct S { F f; };
template <class T> struct TH { T f; int g() const { return f(); } int h() { return f(); } };
W gw; V &gv = gw; const F gf{}; F gn{}; const S gs{}; S gt{};
int main() {  static V &sv = *new W; std::printf("%d\n", sv());
  F x{}; W wv; const Q q(x, wv); Q k(x, wv); S s; const S cs{}; const S &rs = s; const S *ps = &s; S sa[2]; const S ca[2]{};
  std::printf("%d %d %d %d %d %d %d\n", q.s(), k.t(), q.u(), k.w(), q.x(), q.l(), k.l2());
  std::printf("%d %d %d %d %d %d %d\n", q.f(), q.m(), q.c(), q.r(), q.a[0](), q.tc(), q.d());
  std::printf("%d %d %d %d %d %d %d\n", k.f(), k.m(), k.c(), k.r(), k.a[0](), k.tc(), k.d(2));
  std::printf("%d %d %d %d %d %d\n", s.f(), cs.f(), rs.f(), ps->f(), sa[1].f(), ca[1].f());
  std::printf("%d %d %d %d %d\n", gf(), gv() + gn(), gs.f(), gt.f(), S{}.f());
  D1 d1; const D1 e1{}; std::printf("%d %d %d %d\n", d1.f(), e1.f(), d1.g(), d1.h());
  TH<F> t1; const TH<F> t2{}; TH<const F> t3{}; std::printf("%d %d %d %d %d\n", t1.f(), t2.f(), t3.f(), t1.g(), t1.h());
  std::printf("%d %d %d\n", q.f(7), k.v(), q.v());
  V &lv = wv; CF lc{}; CG lg{}; std::printf("%d %d %d\n", lv(), lc(), lg());
  return 0; }
