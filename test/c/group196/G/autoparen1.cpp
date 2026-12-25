// `auto x(e)' is `auto x = e' ([dcl.type.auto.deduct]/2.2; 1.6.196): it was `not lowered yet: auto(x)'
#include <cstdio>
#include <utility>
struct P { int a; };
struct C { int v; explicit C(int a) : v(a) {} C(const C &) = default; };
P mk() { return {4}; }
int x = 3; int &rx() { return x; }
auto g(5); static auto g2(2.5); const auto g3(7); namespace n { auto w(3); }
int main() {
  int k = 2; auto e(5); auto e2(k); auto f = [k] { return k; }; auto fg(f); auto h{f}; P p{3}; auto q(p); std::printf("%d %d %d %d %d\n", e, e2, fg(), h(), q.a);
  auto m(std::move(k)); auto pm(std::move(p)); auto r1(mk()); auto r2(mk().a); auto l([] { return 1; }); std::printf("%d %d %d %d %d\n", m, pm.a, r1.a, r2, l());
  static auto s(6); const auto c(7); auto *gp(&g); auto &r(g); const auto &cr(5); auto &&rr(8); auto a1(1), b1(2);
  for (auto i(0); i < 2; i++) std::printf("%d ", i);
  if (auto z(3); z) std::printf("%d ", z);
  std::printf("%d %g %d %d %d %d %d %d %d %d %d %d\n", g, g2, g3, n::w, s, c, *gp, r, cr, rr, a1, b1);
  decltype(auto) a(x); decltype(auto) b(rx()); b = 9; C o(4); auto d(o); auto e3(C(5)); const auto *op(&o); auto sz(static_cast<long>(a)); std::printf("%d %d %d %d %d\n", x, a, d.v + e3.v, op->v, (int)sizeof(sz));
}
