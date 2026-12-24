#include <cstdio>
constexpr int four() { return 4; }
enum class H { u = four(), v }; enum class M { u = four() + 1, v }; enum K { kk = four() * 2, k2 = kk + 1 };
struct S { enum E { u = four() + 6 }; enum class F { u = four() + 7 }; }; namespace n { enum G { u = four() + 8 }; enum class H { u = four() + 9 }; }
template <class T> struct TT { enum { u = sizeof(T) + four() }; };
int main() {
  enum L { u = four() + 20 }; enum class LM { u = four() + 21 };
  printf("%d %d %d %d %d %d\n", (int)H::u, (int)H::v, (int)M::u, (int)M::v, kk, k2);
  printf("%d %d %d %d %d %d\n", S::u, (int)S::F::u, n::u, (int)n::H::u, TT<int>::u, TT<char>::u); printf("%d %d\n", u, (int)LM::u);
  H h = H::u; switch (h) { case H::u: puts("hu"); break; case H::v: puts("hv"); } M m = static_cast<M>(5); puts(m == M::u ? "eq" : "ne"); return 0;
}
