constexpr double f(double d) { return d * 2; } struct S { static constexpr int k = f(1e30); static constexpr int j = f(2.5); static constexpr char c = f(200); }; static_assert(S::j == 5);
