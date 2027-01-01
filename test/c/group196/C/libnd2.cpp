#include <limits>
#include <optional>
#include <tuple>
#include <utility>
#include <algorithm>
#include <numeric>
#include <cmath>
int cnt() { return 1; }
namespace mine { template <class T> T max(T a, T b) { return a < b ? b : a; } struct vector { bool empty() const { return true; } }; }
int main() {
  std::numeric_limits<int>::max();
  std::optional<int> o(3); o.value(); o.has_value(); *o; o.value_or(2);
  int a[3] = {3, 1, 2};
  std::count(a, a + 3, 1);
  std::remove(a, a + 3, 1);
  std::unique(a, a + 3);
  std::copy(a, a + 1, a + 2);
  std::accumulate(a, a + 3, 0);
  std::make_pair(1, 2);
  std::get<0>(std::make_tuple(1, 2));
  std::exchange(a[0], 2);
  std::swap(a[0], a[1]);
  std::min_element(a, a + 3);
  std::abs(-3);
  std::as_const(a[0]);
  std::begin(a);
  std::fmin(1.0, 2.0);
  mine::max(1, 2); mine::vector mv; mv.empty(); cnt();
  std::max({1, 2, 3});
  std::clamp(1, 2, 3);
  std::pair<int, int> p(1, 2); p.first;
}
