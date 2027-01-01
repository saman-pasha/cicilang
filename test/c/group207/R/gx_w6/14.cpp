#include <string_view>
struct K { static constexpr std::string_view names[] = {"a", "bb", "ccc"}; static constexpr auto sub = names[1].substr(1); }; static_assert(K::sub.size() == 1);
