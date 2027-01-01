// std::move of a closure is its value ([expr.xvalue]; 1.6.196): it was `move of a non-owner: 'a''
#include <cstdio>
#include <utility>

template <class F> int run(F f) { return f(); }
template <class F> int run2(F &&f) { return std::forward<F>(f)() + std::move(f)(); }
template <class F> struct H { F f; H(F g) : f(std::move(g)) {} int go() { return f(); } };
int main() {
  int k = 7; auto a = [k] { return k; };
  std::printf("%d %d\n", run(std::move(a)), run2(std::move(a))); H<decltype(a)> h(std::move(a)); std::printf("%d\n", h.go());
  auto b = std::move(a); const auto c = std::move(a); decltype(a) d = std::move(a); auto e(std::move(a)); auto f{std::move(a)};
  auto g = [k] { return k + 1; }; auto g2 = std::move(g);
  std::printf("%d %d %d %d %d %d %d\n", b(), c(), d(), e(), f(), g(), g2());
  auto &&rr = std::move(a); auto m = [x = std::move(a)] { return x() + 1; }; std::printf("%d %d\n", rr(), m());
}
