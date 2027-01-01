int g(int); struct A { int v, w; constexpr A(int i) : v(0), w(1) { v = i; w = g(3); } };
