struct P { int v; constexpr P(int a) : v(a) {} P(double d) : v(d) {} }; struct S { static constexpr P r{2.5}; };
