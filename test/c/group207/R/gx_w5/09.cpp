#include <array>
struct L { static constexpr std::array<int, 3> a = {1, 2, 3}; static constexpr std::size_t n = a.size(); }; static_assert(L::n == 3);
