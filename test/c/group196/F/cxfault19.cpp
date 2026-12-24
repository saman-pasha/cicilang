struct S { int v; constexpr S(int x) : v(1 / x) {} constexpr int g(int k) const { return v / k; } };
constexpr S s(1);
constexpr int a2 = s.g(0);
