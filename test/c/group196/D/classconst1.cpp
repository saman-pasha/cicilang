#include <cstdio>
struct C { constexpr operator int() const { return 3; } };
constexpr C cc{};
int a1[cc];
enum { e = cc, e1 };
struct M { int m[cc]; int b : cc; int c : 3; };
static_assert(cc == 3, "");
static_assert(cc, "");
template <int N> struct V { enum { v = N }; };
int main() { int l[cc]; switch (3) { case cc: printf("case\n"); } int q[C()]; printf("%d %d %d %d %d %d\n", (int) sizeof a1, e, e1, (int) sizeof l, (int) sizeof(M), (int) sizeof q); }
