extern "C" int printf(const char *, ...);
constexpr unsigned long long a1(unsigned v) { return ~v; } constexpr long long a2(unsigned short s) { return ~s; } constexpr long long a3(unsigned v) { return -v; }
constexpr long long a4(int i, unsigned u) { return i < u; } constexpr long long a5(int i, unsigned u) { return i + u; } constexpr long long a6(long i, unsigned u) { return i - u; }
constexpr int a7(unsigned char c) { c += 300; return c; } constexpr int a8(unsigned char c) { return (unsigned char)(c + 200) + (c - 1); } constexpr long long a9(unsigned u) { u /= -1; return u; }
constexpr long long b1(unsigned u) { return u >> 1 << 3; } constexpr long long b2(int i) { return i >> 1; } constexpr long long b3(unsigned u) { u >>= 1; u ^= 0xffffffffu; return u % 1000; }
constexpr unsigned hash(const char *s) { unsigned h = 2166136261u; while (*s) { h ^= (unsigned char)*s++; h *= 16777619u; } return h; }
constexpr unsigned long long hash64(const char *s) { unsigned long long h = 14695981039346656037ull; for (; *s; ++s) h = (h ^ *s) * 1099511628211ull; return h; }
constexpr int b4() { int n = 0; for (unsigned i = 3; i-- > 0;) n += i; return n; } constexpr int b5() { int n = 0; for (int i = -3; i < 3; ++i) n = n * 10 + i * i; return n; }
constexpr int b6() { bool b = false; b = 7; return b + b; } constexpr int b7() { signed char c = -128; c--; return c; } constexpr int b8() { short s = 32767; ++s; return s; } constexpr long long b9() { unsigned long v = 0; return --v % 1000; }
struct T { unsigned char u; int i; unsigned w : 5; int z : 3; constexpr T(int a) : u(a), i(a), w(a), z(a) {} constexpr T &inc() { u++; w++; z--; return *this; } }; constexpr int c1() { T t(255); t.inc(); return t.u * 10000 + t.w * 100 + t.z; }
constexpr int c2() { T t(3); T *p = &t; p->w = 35; p->z = p->w + 1; p->u -= 5; return p->u * 10000 + p->w * 100 + p->z; }
union Un { unsigned char c; int i; }; constexpr int c3() { Un u{}; u.c = 255; u.c++; return u.c; } constexpr int c4(int x) { int y = (unsigned char)(x += 300); return y; }
constexpr long long c5(unsigned a, unsigned b) { return a > b ? a - b : b - a; } constexpr long long c6(unsigned a, int b) { return (a - b) * 2ll; } constexpr int c7(unsigned a) { switch (a - 1) { case 4294967295u: return 1; case 0: return 2; } return 3; }
constexpr long c8(int a) { return a * 1000000l * 1000000; } constexpr long long c9(unsigned a) { return (a << 31) + (a << 1); }
constexpr unsigned long long d1(unsigned long long x) { x ^= x >> 33; x *= 0xff51afd7ed558ccdull; x ^= x >> 33; return x; }
constexpr int d2(char c) { return c < 0 ? 1 : 2; } constexpr int d3(const unsigned char *p) { return p[0] + p[1]; } constexpr unsigned char arr[] = {250, 251}; constexpr int d4() { unsigned a[3] = {1, 2, 3}; a[0] -= 2; return a[0] / 2 == 2147483647; }
constexpr auto A1 = a1(5), A2 = a1(0); constexpr auto B1 = a2(1), B2 = a3(1), B3 = a4(-1, 1), B4 = a5(-2, 1), B5 = a6(-2, 1); constexpr int C1 = a7(1), C2 = a8(100), C3 = a8(0); constexpr long long D1 = a9(5), D2 = a9(4294967295u), D3 = b1(4294967295u), D4 = b2(-5), D5 = b3(7);
constexpr unsigned H = hash("hello"); constexpr unsigned long long H6 = hash64("hello"); constexpr int E1 = b4(), E2 = b5(), E3 = b6(), E4 = b7(), E5 = b8(); constexpr long long E6 = b9(); constexpr int F1 = c1(), F2 = c2(), F3 = c3(), F4 = c4(5); constexpr long long G1 = c5(1, 3), G2 = c6(1, 3), G3 = c8(5), G4 = c9(3); constexpr int G5 = c7(0), G6 = c7(1), I1 = d2(-1), I2 = d3(arr), I3 = d4(); constexpr unsigned long long J = d1(12345678901234567ull);
int main() { printf("%llu %llu\n", A1, A2); printf("%lld %lld %lld %lld %lld\n", B1, B2, B3, B4, B5); printf("%d %d %d %lld %lld %lld %lld %lld\n", C1, C2, C3, D1, D2, D3, D4, D5); printf("%u %llu\n", H, H6); printf("%d %d %d %d %d %lld\n", E1, E2, E3, E4, E5, E6);
  printf("%d %d %d %d\n", F1, F2, F3, F4); printf("%lld %lld %lld %lld %d %d %d %d %d %llu\n", G1, G2, G3, G4, G5, G6, I1, I2, I3, J); return 0; }
