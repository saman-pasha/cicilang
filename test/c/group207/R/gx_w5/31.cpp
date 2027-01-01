#include <iterator>
struct P { int v; constexpr P(int x) : v(x) {} }; struct K { static constexpr P a[] = {1, 2, 3}; static constexpr int b[] = {1, 2}; static constexpr auto n = std::size(a); static constexpr auto m = std::size(b); static constexpr auto e = std::end(b) - std::begin(b); }; static_assert(K::n == 3 && K::m == 2 && K::e == 2);
