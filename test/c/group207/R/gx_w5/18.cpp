#include <string_view>
constexpr std::string_view sv = "hello"; constexpr auto len = sv.size(); static_assert(len == 5);
