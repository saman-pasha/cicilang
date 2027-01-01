struct A { int a, b; }; static const A loc[2] = {{1, 2}, {3, 4}}; int n = 3; constexpr int c = 3;
int f(int q) {
  if constexpr (loc[0].a) return 3;
  if constexpr (n) return 3;
  if constexpr (q == 1) return 3;
  if constexpr (c == 3) return 4;
  return 0; }
int g(int q) noexcept(loc[0].a) { return q; }
int h(int q) noexcept(n) { return q; }
int main() { return f(1); }
