extern "C" int printf(const char *, ...);
constexpr int tab[3] = { 5, 6, 7 }; constexpr int k = 3; struct P { int a, b; }; constexpr P pp = { 1, 2 };
namespace n { constexpr int tb[2] = { 8, 9 }; constexpr int j = 4; constexpr P q = { 3, 4 }; }
constexpr int ct(int i) { return ::tab[i]; }
constexpr int cu(int i) { return ::tab[i] + ::k + ::pp.b + n::tb[1] + n::j + n::q.a + ::n::tb[0]; }
struct S { static constexpr int st[2] = { 11, 12 }; };
constexpr int cs(int i) { return ::S::st[i] + S::st[0]; }
constexpr const int *cp() { return &::tab[1]; }
static_assert(ct(1) == 6, ""); static_assert(cu(0) == 5 + 3 + 2 + 9 + 4 + 3 + 8, ""); static_assert(cs(1) == 23, ""); static_assert(*cp() == 6, "");
int main() { int i = 2; printf("%d %d %d\n", ct(1), cu(i), cs(i - 1)); }
