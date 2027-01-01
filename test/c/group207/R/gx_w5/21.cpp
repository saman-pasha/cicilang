constexpr int sq(int x) { return x * x; } constexpr int (*pf)(int) = &sq; static_assert((*pf)(2) == 4); constexpr int z = pf(5); static_assert(z == 25);
