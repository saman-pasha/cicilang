struct A { int v; constexpr A(int i) : v(i > 0 ? i : throw 2) {} int m = v ? v + 1 : throw 9; };
