struct S { int v; constexpr S(int x) : v(1 / x) {} };
constexpr S s1(0);
