#include <array>
struct C { static constexpr std::array a{3, 1, 2}; static constexpr int f = a[2]; static constexpr int n = a.size(); }; static_assert(C::f == 2 && C::n == 3); inline constexpr std::array g{1, 2}; static_assert(g.size() == 2); int main() { return 0; }
