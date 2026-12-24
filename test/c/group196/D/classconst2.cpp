#include <cstdio>
struct C { constexpr operator int() const { return 3; } };
constexpr C cc{};
template <int N> struct V { enum { v = N }; };
template <int N> int f() { return N; }
int main() { printf("%d %d\n", V<cc>::v, f<cc>()); }
