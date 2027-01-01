constexpr int g(int n) { int x = n; x += 3; return x; }
constexpr int b1 = g(1); constexpr int b2 = b1 + 1; constexpr int b3 = b2 + g(b1); static_assert(b3 == 12);
constexpr int c3 = b2 + g(4); static_assert(c3 == 12);
constexpr int d3 = g(4) + 5; static_assert(d3 == 12);
constexpr int e2 = b1 + 1, e3 = e2 + g(b1); static_assert(e3 == 12);
constexpr int h2 = b1 + 1, h3 = h2 + 2; static_assert(h3 == 7);
constexpr int i2 = 5, i3 = i2 + g(4); static_assert(i3 == 12);
constexpr int j2 = 5, j3 = i2 + g(4); static_assert(j3 == 12);
