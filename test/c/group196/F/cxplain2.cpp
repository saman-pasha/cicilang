struct S { int v; constexpr S(int x) : v(x) {} operator int() const; };
S::operator int() const { return v; }
constexpr S s(3);
constexpr int k = s;
