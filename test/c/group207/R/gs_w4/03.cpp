struct A { int v; constexpr A(int i) : v(i) { if (!v) throw 2; } };
