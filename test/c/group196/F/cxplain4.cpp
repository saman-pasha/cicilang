struct S { int v; constexpr S(int x) : v(x) {} friend int operator+(const S &a, int b) { return a.v + b; } };
constexpr S s(3);
constexpr int b = s + 1;
