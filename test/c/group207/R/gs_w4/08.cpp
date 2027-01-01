int g(int); struct A { int v, w; constexpr A(int i) : v(i), w(g(3)) {} };
