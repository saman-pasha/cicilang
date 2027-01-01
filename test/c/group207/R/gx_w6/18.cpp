#include <array>
#include <algorithm>
struct C { static constexpr std::array a{3, 1, 2}; static constexpr auto sorted() { auto b = a; std::sort(b.begin(), b.end()); return b; } static constexpr int mx = *std::max_element(a.begin(), a.end()); }; static_assert(C::sorted()[0] == 1 && C::mx == 3); int main() { return 0; }
