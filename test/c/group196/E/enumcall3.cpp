extern "C" int printf(const char *, ...);
constexpr int four() { return 4; }
struct S { enum class E { u = 24 }; enum { u = 34, v }; enum { w = four(), z = v + 1 }; enum F { q = 9, r = four() }; int g() { return u * 1000 + (int) E::u; } };
template <int K> struct T { enum class E { u = 1 + K }; enum { u = K, v = K + 5 }; enum { w = four() }; }; enum { u = 77, w = 78 };
int main() { printf("%d %d %d %d %d %d %d %d %d\n", (int) S::E::u, S::u, S::v, S::w, S::z, S::q, S::r, S().g(), u); printf("%d %d %d %d %d\n", (int) T<3>::E::u, T<4>::u, T<5>::v, T<6>::w, S().v); }
