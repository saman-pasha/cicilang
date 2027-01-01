#include <string_view>
#include <array>
struct K { static constexpr std::array<std::string_view, 2> ar = {"x", "yz"}; static constexpr bool e = ar[1] == "yz"; }; static_assert(K::e);
