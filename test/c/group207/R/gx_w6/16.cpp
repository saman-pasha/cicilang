#include <string_view>
#include <iterator>
struct K { static constexpr std::string_view names[] = {"a", "bb", "ccc"}; static constexpr std::size_t n = std::size(names); }; static_assert(K::n == 3); static_assert(K::names[0] == "a");
