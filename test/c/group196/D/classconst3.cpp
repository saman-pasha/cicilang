#include <cstdio>
struct C { int k; constexpr C(int a) : k(a) { } constexpr operator int() const { return k; } };
struct T { constexpr explicit operator bool() const { return true; } };
struct L { static constexpr C c5{5}; int a[c5]; };
namespace n { constexpr C c6{6}; int g[c6]; }
constexpr C cc{3};
static_assert(T(), ""); static_assert(cc, ""); constexpr T tt{}; static_assert(tt, "");
template <class X> struct Q { static constexpr C w{sizeof(X)}; char b[w]; };
template <int N, class X = int> struct A { X v[N]; };
int main() { A<cc> a; A<cc, char> b; printf("%d %d %d %d %d\n", (int) sizeof(L), (int) sizeof n::g, (int) sizeof(Q<long>), (int) sizeof a, (int) sizeof b);
  constexpr C l2{7}; int z[l2]; for (int i = 0; i < l2; i++) z[i] = i; printf("%d %d\n", (int) sizeof z, z[6]); }
