extern "C" int printf(const char *, ...);
int t = 9, a = 3; int f(); const int q = f(); int f() { return 6; } enum { K = 4 }; struct Big { char c[24]; };
enum class E { t = 5, u = t + 1, v, a = -t, b = a * 2, q = t * t, r = q + K, s = 'a', w = s < q ? t : 7 }; enum F { fa = 1 << 3, fb = fa | 2, fc = ~fa, fd = sizeof(Big), fe = fd - 1, ff };
enum class W : unsigned long long { t = 1ULL << 63, u = t + 1, v }; enum class C : char { a = 'x', b, c = b + 1 };
template <int N> struct G { enum { t = N, u = t * 2, v = u + (N > 0 ? G<N - 1>::v : 0) }; }; template <> struct G<0> { enum { t, u, v }; };
enum class Level { low = -1, high = 1, none = 0 }; enum Flag { low = 1, mid = 1 << low, high = 1 << mid, none = 2, some = 10 / none };
int g(int t) { enum class L { t = 2, u = t * 3 }; enum { a = 1, b = a + 6, c = b << a }; return t * 1000 + (int) L::u * 100 + c; }
struct S { static int t; enum { t2 = 3, u = t2 + 1 }; enum class M { u = 8, x = u / 2 }; }; int S::t = 1;
int n1 = 7, n2 = 8; enum class H { n1 = -1, n2, w = 8 / (n2 + 1) }; enum class I { n1, w = 8 / (n1 - 1) }; enum class O { a = 5, o1 = a + sizeof(Big), o2 = a > 3 ? a : -a }; enum class J : unsigned long long { big = 0x7fffffffffffffffULL, next, t = 5, u = t + 1 };
int main() {
  printf("%d %d %d %d %llu %d\n", (int) H::w, (int) I::w, (int) O::o1, (int) O::o2, (unsigned long long) J::next, (int) J::u);
  printf("%d %d %d %d %d %d %d %d\n", (int) E::u, (int) E::v, (int) E::a, (int) E::b, (int) E::q, (int) E::r, (int) E::s, (int) E::w); printf("%d %d %d %d %d\n", fb, fc, fd, fe, ff);
  printf("%llu %llu %c %c\n", (unsigned long long) W::u, (unsigned long long) W::v, (char) C::b, (char) C::c); printf("%d %d\n", G<3>::v, g(1)); printf("%d %d %d\n", mid, high, some);
  int t = 1; { enum { t = 5, u = t + 1 }; printf("%d %d\n", t, u); } const int a = 2; enum class N { a = 7, b = a + 1 }; enum { z = a + 1 }; printf("%d %d %d %d %d\n", t, (int) N::b, z, S::u, (int) S::M::x);
}
