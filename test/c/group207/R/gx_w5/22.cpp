constexpr int sq(int x) { return x * x; } struct U { static constexpr int (*pf)(int) = &sq; }; static_assert((*U::pf)(2) == 4);
