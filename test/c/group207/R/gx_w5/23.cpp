constexpr int sq(int x) { return x * x; } struct U { static constexpr int (*pf)(int) = &sq; static constexpr int r = (*pf)(2); }; static_assert(U::r == 4);
