struct A { int v; constexpr A(int i) : v(i) {} int m = v ? v + 1 : throw 9; };
