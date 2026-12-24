extern "C" int printf(const char *, ...);
constexpr int four() { return 4; }
enum class H { u = four(), v }; enum class M { u = four() + 1, v }; enum N { nu = four(), u = four() * 3 }; namespace n { enum class H { u = four() + 7 }; enum { u = four() + 9 }; int f() { return u + (int) H::u; } }
struct S { enum class E { u = four() + 20 }; enum { u = four() + 30 }; int g() { return u + (int) E::u; } }; template <int K> struct T { enum class E { u = four() + K }; enum { w = four() - K }; };
template <H h> struct Q { static constexpr int k = (int) h; }; static_assert((int) H::u == 4 && (int) M::u == 5 && u == 12);
int main() { enum class L { u = four() + 50 }; enum class P { u = four() + 60 }; { enum { u = four() + 70 }; printf("%d ", u); } H h = H::u; int z = 0; switch (h) { case H::u: z = 1; break; case H::v: z = 2; } M m = M::v; switch (m) { case M::u: z += 10; break; case M::v: z += 20; }
  printf("%d %d %d %d %d %d %d %d\n", (int) H::u, (int) M::u, u, (int) H::v, (int) n::H::u, n::u, n::f(), z); printf("%d %d %d %d %d %d %d %d %d\n", (int) S::E::u, S::u, S().g(), (int) L::u, (int) P::u, (int) T<3>::E::u, (int) T<5>::E::u, T<1>::w, Q<H::v>::k); }
