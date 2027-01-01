#include <string_view>
#include <array>
struct K { static constexpr std::string_view names[] = {"a", "bb", "ccc"}; static constexpr std::size_t l = names[2].size(); }; static_assert(K::l == 3);
