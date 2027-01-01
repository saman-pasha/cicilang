constexpr int sq(int x) { return x * x; } constexpr int (*pf)(int) = sq; static_assert(pf(2) == 4);
