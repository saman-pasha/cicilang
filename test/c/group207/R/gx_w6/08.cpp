#include <string_view>
#include <array>
#include <utility>
struct K { static constexpr std::string_view names[] = {"a", "bb", "ccc"}; static constexpr std::size_t n = std::size(names); static constexpr std::size_t l = names[2].size(); static constexpr std::pair<int, char> pr{3, 'c'}; static constexpr int f = pr.first; static constexpr std::array<std::string_view, 2> ar = {"x", "yz"}; static constexpr bool e = ar[1] == "yz"; static constexpr auto sub = names[1].substr(1); };
static_assert(K::n == 3 && K::l == 3 && K::f == 3 && K::e); static_assert(K::sub.size() == 1); static_assert(K::names[0] == "a"); int main() { return 0; }
