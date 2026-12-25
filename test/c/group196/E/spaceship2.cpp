#include <compare>
#include <cstdio>
#include <cmath>
int n; int nx() { std::printf("n"); return ++n; }
double dx(double d) { std::printf("d"); return d; }
struct R { int k; R(int k) : k(k) { std::printf("+%d", k); } ~R() { std::printf("-%d", k); } int g() const { return k; } };
constexpr int cmp(int a, int b) { auto r = a <=> b; return r < 0 ? -1 : r > 0 ? 1 : 0; }
constexpr double half(double d) { return d / 2; }
template <class T, class U> int c3(T a, U b) { auto r = a <=> b; return r < 0 ? -1 : r > 0 ? 1 : r == 0 ? 0 : 9; }
int main() {
  static_assert(cmp(1, 2) == -1 && cmp(2, 2) == 0); static_assert((half(3.0) <=> half(2.0)) > 0);
  auto r = nx() <=> nx(); std::printf(" %d\n", r < 0);
  auto s = dx(1.5) <=> dx(NAN); std::printf(" %d %d\n", s < 0, s == std::partial_ordering::unordered);
  int i = 5; auto t = i++ <=> i++; std::printf("%d %d\n", i, t < 0);
  auto u = R(3).g() <=> R(2).g(); std::printf(" %d\n", u > 0);
  int a[3] = {1, 2, 3}; int *p = a; auto v = *p++ <=> *p++; std::printf("%d %d\n", (int)(p - a), v < 0);
  std::printf("%d %d %d %d\n", c3(1, 2L), c3('b', 'a'), c3(2.5, 2.5), c3(1.0, NAN));
  if ((nx() <=> 2) > 0) std::printf(" gt\n");
  return (n <=> 3) == 0 ? 0 : 1;
}
