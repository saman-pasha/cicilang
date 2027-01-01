constexpr int sq(int x) { return x * x; } struct U { static constexpr int k = 8; static constexpr int (*pf)(int) = sq; static constexpr int r = sq(k) + pf(2); }; static_assert(U::r == 68);
