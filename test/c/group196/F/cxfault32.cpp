constexpr int f(int a) { return 1 / a; }
constexpr int g(int a) { int k = 3;
  return f(a - 1) + k; }
constexpr int c5 = g(1);
