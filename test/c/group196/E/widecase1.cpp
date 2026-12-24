// a case label whose value is past 60 bits, an enumerator's and a folded one's (1.6.196)
extern "C" int printf(const char *, ...);
enum class E : unsigned long long { a = 1ULL << 63, b = 2 }; enum F : unsigned long long { fa = 0xffffffffffffffffULL, fb = 1ULL << 61 };
int t(E e) { switch (e) { case E::a: return 1; case E::b: return 2; } return 0; } int u(F f) { switch (f) { case fa: return 3; case fb: return 4; } return 0; } int v(unsigned long long x) { switch (x) { case 1ULL << 63: return 5; case (1ULL << 63) | 1: return 6; case 18446744073709551615ULL: return 7; } return 0; }
int main() { printf("%d %d %d %d %d %d %d\n", t(E::a), t(E::b), u(fa), u(fb), v(1ULL << 63), v((1ULL << 63) + 1), v(-1)); }
