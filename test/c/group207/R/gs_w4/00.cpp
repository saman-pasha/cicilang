struct A { int v; constexpr A(int i) : v(i > 0 ? i : throw 2) {} };
