struct P { int v; constexpr P(int a) : v(a) {} P(double d) : v(d) {} }; struct S { static constexpr P s = {2.5}; };
