#include <cstdio>
static const char g[] = "gg";
struct S { static constexpr auto &m = g; static constexpr const auto &k = "abc"; static inline auto &j = "xy"; };
int main() { printf("%s %zu %s %s\n", S::m, sizeof S::m, S::k, S::j); }
