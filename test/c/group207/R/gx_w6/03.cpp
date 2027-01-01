#include <limits>
#include <array>
#include <string_view>
struct L { static constexpr int mx = std::numeric_limits<int>::max(); static constexpr std::array<int, 3> a = {1, 2, 3}; static constexpr std::size_t n = a.size(); static constexpr std::string_view sv = "hello"; static constexpr auto len = sv.size(); static constexpr int a0 = a[0] + a[2]; static constexpr double inf = std::numeric_limits<double>::infinity(); };
static_assert(L::n == 3 && L::len == 5 && L::a0 == 4); int main() { return 0; }
