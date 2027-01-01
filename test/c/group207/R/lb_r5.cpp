#include <flat_map>
#include <cstdio>
#include <ranges>
#include <vector>
#include <algorithm>
#include <tuple>
#include <functional>
namespace n1 {
int go() { std::flat_map<int, int> m{{2, 2}, {1, 1}}; return m.begin()->first - 1; }
}
namespace n2 {
int go() { std::vector<int> a{3, 1, 2}, b{4, 5, 6}; auto z = std::views::zip(a, b); printf("%d ", (int)(z.end() - z.begin())); std::ranges::sort(z, [](const auto &p, const auto &q) { return std::get<0>(p) < std::get<0>(q); }); for (auto [x, y] : z) printf("%d%d ", x, y); printf("%d\n", (int)std::ranges::distance(z)); return 0; }
}
namespace n3 {
typedef long dt;
int go() { std::tuple<long, long> d(5L, -2L); return std::apply([](auto... ds) { return std::ranges::min({dt(ds)...}, [](auto a, auto b) { return (a < 0 ? -a : a) < (b < 0 ? -b : b); }); }, d) + 10; return 0; }
}
namespace n4 {
typedef long dt; template <class... T> long f(T... ds) { return std::ranges::min({dt(ds)...}, [](auto a, auto b) { return a < b; }); }
int go() { return f(5, 2L) * 10 + std::ranges::min({4L, 3L}); }
}
namespace n5 {
int go() { return std::ranges::min({4L, 3L}) * 10 + std::min({5, 2}) + std::ranges::max({4, 6}, std::ranges::greater{}); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
