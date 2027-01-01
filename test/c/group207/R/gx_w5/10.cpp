#include <array>
struct L { static constexpr std::array<int, 3> a = {1, 2, 3}; static constexpr int a0 = a[0] + a[2]; }; static_assert(L::a0 == 4);
