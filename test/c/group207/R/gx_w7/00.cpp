struct P { int v; constexpr P(int a) : v(a) {} P(double d) : v(d) {} }; constexpr P r{2.5}; constexpr P s(2.5); constexpr P t = {2.5};
