#include <algorithm>
#include <cstdio>
#include <optional>
#include <string_view>
constexpr std::string_view v = "a message"; static_assert(v == "a message" && v.substr(2, 3) == "mes" && v.find('m') == 2 && v < "b" && v.compare("a") > 0); constexpr auto w = v.substr(2, 3); constexpr const char *d = v.data();
constexpr std::optional<int> o = 5, e; static_assert(*o == 5 && !e && e.value_or(3) == 3 && o == 5); constexpr int k[] = {3, 1, 2}; constexpr const int *m = std::max_element(k, k + 3), *f = std::find(k, k + 3, 2); static_assert(f - k == 2);
static_assert(__builtin_strlen("abc") == 3 && __builtin_memcmp("ab", "ab", 2) == 0);
int main() { std::printf("%s %.*s %d %d %d %d\n", d, (int)w.size(), w.data(), *o, e.has_value(), *m, *f); return 0; }
