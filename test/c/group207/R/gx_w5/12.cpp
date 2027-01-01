#include <limits>
struct L { static constexpr int mx = std::numeric_limits<int>::max(); static constexpr double inf = std::numeric_limits<double>::infinity(); }; static_assert(L::mx == 2147483647); static_assert(L::inf > 1e308);
