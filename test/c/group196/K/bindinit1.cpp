#include <cstdio>
#include <initializer_list>
struct A2 { int x, y; };
int main() {
  A2 p{1, 2}; int ar[2] = {5, 6};
  [[maybe_unused]] auto [a, b] = p;
  auto [c, d]{p}; auto &[e, f](p); e = 7;
  const auto [g, h](A2{8, 9});
  for ([[maybe_unused]] auto [i, j] : {A2{1, 2}, A2{3, 4}}) std::printf("%d ", i);
  if (auto [k, l]{p}; k) std::printf("%d %d\n", k, l);
  auto [m, n]{ar};
  [] { std::puts("x"); }();
  std::printf("%d %d %d %d %d %d\n", c, d, p.x, g, h, m + n); }
