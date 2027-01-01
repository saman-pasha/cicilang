#include <concepts>
#include <cstdio>
int f(std::integral auto x) { return 1; }
int f(std::floating_point auto x) { return 2; }
template <std::integral... Ts> int g(Ts... xs) { return sizeof...(xs); }
int g(auto... xs) { return 100 + sizeof...(xs); }
template <std::same_as<int> T> int h(T x) { return 3; }
template <typename T> int h(T x) { return 4; }
std::integral auto r(int k) { return k * 2L; }
int late(auto x);
int late(auto x, auto y);
int k(std::derived_from<int> auto x);
int k(...) { return 9; }
int late(auto x) { return sizeof(x); }
int late(auto x, auto y) { return sizeof(x) + 10 * sizeof(y); }
int main() {
  std::printf("%d %d %d %d %d %d\n", f(1), f(2.5), g(1, 2L, 'c'), g(1, 2.5), g(), h(1) * 10 + h('c'));
  std::printf("%ld %d %d %d\n", r(4), late(1.5), late('c', 2), k(3));
  static_assert((std::integral<int>));
  bool b = (std::integral<char>) && (std::floating_point<float>);
  std::printf("%d\n", b);
  return 0;
}
