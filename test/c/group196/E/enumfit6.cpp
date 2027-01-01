extern "C" int printf(const char *, ...);
#include <cstdint>
constexpr int f(int k) { return 300 - k; } constexpr long long K = 255; enum A : unsigned char { a = f(100), b, c = K }; enum class B : std::uint8_t { x = 0xff, y = 'c', z = true }; enum C : signed char { m = -128, n, o = 127 }; enum D : unsigned { p = 4294967295u, q = 0 };
template <class U, int N> struct Q { enum G : U { v = N, w }; enum class H : U { t = N }; }; enum E : long { big = 1L << 40, big2 }; enum Bo : bool { no, yes }; typedef enum : short { s1 = 32766, s2 } Sh; struct S { enum : char { ch = 'x', dh }; }; enum F { u = 4294967295u, big3 = 1LL << 33 };
int main() { printf("%d %d %d %d %d %d %u %d\n", a, b, c, (int)B::x, (int)B::y, n, p, o); printf("%d %d %d %ld %d %d %d %d\n", Q<short, 1000>::w, (int)Q<char, 100>::H::t, (int)sizeof(Q<char, 1>::v), (long)big2, yes, s2, S::dh, (int)sizeof(F)); return 0; }
