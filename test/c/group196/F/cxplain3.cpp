struct S { int v; constexpr S(int x) : v(x) {} friend int get(S s) { return s.v; } };
constexpr int k = get(S(3));
