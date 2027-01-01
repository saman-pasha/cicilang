// ... an enumerator, a bound, a template's argument, a width, a case, a static and a local constant
#include <type_traits>
#include <cstdio>
enum E { A = __builtin_is_constant_evaluated(), B = std::is_constant_evaluated() ? 3 : 4 };
int a[std::is_constant_evaluated() ? 2 : 3];
template <bool X> struct S { static constexpr bool v = X; };
constexpr bool ice = std::is_constant_evaluated(); S<ice> s;
struct Bf { unsigned x : std::is_constant_evaluated() ? 4 : 5; };
constexpr int g(bool c) { return c && std::is_constant_evaluated(); }
constexpr int h1 = g(true);
const int h5 = std::is_constant_evaluated();
int h6 = std::is_constant_evaluated();
constinit int h7 = std::is_constant_evaluated();
static const int h8 = 1 + __builtin_is_constant_evaluated();
struct M { static constexpr bool z = std::is_constant_evaluated(); int k = std::is_constant_evaluated(); };
int f(int v) {
  switch (v) { case std::is_constant_evaluated(): return 5; case 7 + std::is_constant_evaluated(): return 6; }
  return 0;
}
int g6 = g(true);
int main() {
  int q[__builtin_is_constant_evaluated() ? 2 : 3];
  constexpr int r = std::is_constant_evaluated();
  static constexpr int r2 = std::is_constant_evaluated();
  const bool t = std::is_constant_evaluated();
  bool u = std::is_constant_evaluated();
  static int w = std::is_constant_evaluated();
  static int w2 = g(true);
  auto l = []() constexpr { if constexpr (std::is_constant_evaluated()) return 1; else return 2; };
  M m; Bf bf; bf.x = 7;
  int arr2[2 + g(true)];
  switch (3) { case 2 + g(true): std::puts("ok"); }
  std::printf("%d %d %zu %d %d\n", A, B, sizeof a / sizeof *a, decltype(s)::v, bf.x);
  std::printf("%d %d %d %d %d %d %d %d\n", h1, h5, h6, h7, h8, M::z, m.k, g6);
  std::printf("%d %d %d %zu %d %d %d %d %d %d %d %zu\n", f(1), f(0), f(8), sizeof q / sizeof *q, r, r2, t, u, w, w2, l(), sizeof arr2 / sizeof *arr2);
}
