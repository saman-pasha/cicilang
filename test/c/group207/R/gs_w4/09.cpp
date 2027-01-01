struct A { int v, w; constexpr A(int i) : v(i), w(v / 0) {} };
