struct A { int v; constexpr A(int i) : v(i) {} int a[3] = {v ? 1 : throw 1, 2}; const int &r = v ? v : throw 4; };
