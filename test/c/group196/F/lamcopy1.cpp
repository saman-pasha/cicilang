#include <cstdio>
#include <string>
#include <functional>
#include <memory>
#include <utility>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v + 10) { std::printf("c%d ", v); } T(T &&o) : v(o.v + 100) { o.v = -1; std::printf("m%d ", v); } ~T() { std::printf("-%d ", v); } };
namespace b1 {
int run() { T a(1); auto l = [a] { return a.v; }; auto m = l; auto n = std::move(l); std::printf("| %d %d\n", m(), n()); return 0; }
}
namespace b2 {
int run() { T a[2] = {1, 2}; auto l = [a] { return a[1].v; }; a[1].v = 50; std::printf("| %d ", l()); auto m = l; std::printf("| %d\n", m()); return 0; }
}
namespace b3 {
auto mk(int k) { int arr[4] = {k, k + 1, k + 2, k + 3}; return [arr](int i) { return arr[i]; }; } int run() { auto f = mk(5); auto g = f; std::printf("%d %d %zu\n", f(1), g(3), sizeof(f)); return 0; }
}
namespace b4 {
template<class F> int ap(F f) { return f(); } template<class F> int apr(const F &f) { F g = f; return g(); } int run() { T a(3); auto l = [a] { return a.v; }; std::printf("| %d ", ap(l)); std::printf("| %d ", apr(l)); std::printf("| %d\n", ap(std::move(l))); return 0; }
}
namespace b5 {
int run() { std::string s = "a string that is long enough to be allocated"; auto l = [s] { return s.size(); }; std::function<std::size_t()> f = l; auto m = l; std::function<std::size_t()> g = std::move(m); std::printf("%zu %zu %zu\n", l(), f(), g()); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); return 0; }
