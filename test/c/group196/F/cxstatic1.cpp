constexpr auto l = [](int x) { static int k; return x + 1; };
static_assert(l(3) == 4);
