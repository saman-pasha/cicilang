struct S { int v; constexpr int operator+(int k) const { return v / k; } };
constexpr S s{3};
constexpr int a4 = s + 0;
