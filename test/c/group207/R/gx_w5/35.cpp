struct L { static constexpr float t3 = 3; static constexpr double d = 3; static constexpr float f = 3.5f; }; static_assert(L::t3 == 3); static_assert(L::d == 3); static_assert(L::f == 3.5);
