struct S { int v; int m() const { return v; } };
constexpr S s{3};
constexpr int a8 = s.m();
