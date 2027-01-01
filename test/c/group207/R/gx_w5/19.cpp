#include <string_view>
struct L { static constexpr std::string_view sv = "hello"; static constexpr std::size_t len = sv.size(); }; static_assert(L::len == 5);
