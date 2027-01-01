#include <array>
#include <string_view>
#include <tuple>
#include <optional>
struct C { static constexpr std::tuple<int, char> t{1, 'x'}; static constexpr int a = std::get<0>(t); static constexpr std::optional<int> o = 5; static constexpr bool h = o.has_value(); static constexpr int v = *o + o.value_or(1); static constexpr std::optional<int> e{}; static constexpr int w = e.value_or(7); };
static_assert(C::a == 1 && C::h && C::v == 10 && C::w == 7); int main() { return 0; }
