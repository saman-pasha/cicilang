#include <cstdio>
constexpr int four() { return 4; }
template<int N> struct T { enum class G { u = N + four() }; enum { x = four() * N }; enum K { k1 = N, k2 = four() + k1, k3 }; };
template<int N> struct U { enum class G { u = N + 4, w }; };
template<class X> struct W { enum class G { u = sizeof(X) + four(), w }; static constexpr int c = (int)G::w; int f() { return (int)G::u; } };
int main() { printf("%d %d\n", (int)T<3>::G::u, T<3>::x); printf("%d %d\n", (int)U<3>::G::u, (int)U<3>::G::w); printf("%d %d %d\n", T<5>::k1, T<5>::k2, T<5>::k3);
  printf("%d %d %d\n", (int)W<int>::G::w, W<char>::c, W<double>().f()); T<8>::G g = T<8>::G::u; printf("%d\n", (int)g); }
