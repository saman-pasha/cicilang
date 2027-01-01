constexpr int sq(int x) { return x * x; } struct U { static constexpr int (*pf)(int) = &sq; }; constexpr int z = U::pf(5); static_assert(z == 25);
