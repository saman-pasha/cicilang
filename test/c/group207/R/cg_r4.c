int printf(const char *, ...); int puts(const char *);
constexpr int a1[2] = { 1, 2 }; static_assert(a1[1] == 2); int b1[a1[1]]; enum { K1 = a1[0] }; constexpr struct { int x1[2]; char s1[4]; double d1; } c1 = { { 3, 4 }, "ab", 1.5 }; static_assert(c1.x1[1] == 4 && c1.s1[1] == 'b' && c1.s1[3] == 0 && c1.d1 > 1); struct bf1 { int f1 : a1[1]; };
int go1(void) { constexpr int l1[] = { 5, 6, 7 }; static_assert(l1[2] == 7); int v1[l1[0]]; constexpr char st1[] = "xyz"; switch (6) { case l1[1]: break; default: return 1; } static int si1 = l1[1]; enum { L1 = sizeof l1 / sizeof l1[0] }; printf("%zu %d %zu %d %d %zu\n", sizeof b1, K1, sizeof v1, si1, L1, sizeof(struct bf1)); return st1[0] == 'x' ? 0 : 1; }
int go2(void) { unsigned _BitInt(128) b2 = 0xfffffffffffffffffuwb; return (int)(b2 >> 64); }
unsigned _BitInt(200) g3 = 0x123456789abcdef0123456789abcdefuwb; _BitInt(100) h3 = -1267650600228229401496703205375wb / 7; enum : unsigned long { E3 = (unsigned long)(0xffffffffffffffff0000uwb >> 16) }; _Static_assert(0x1ffffffffffffffffuwb > 0xffffffffffffffffuwb);
int go3(void) { unsigned _BitInt(130) w3 = 340282366920938463463374607431768211456uwb; auto t3 = 0x10000000000000000wb; printf("%llx %llx %lld %d %d %zu %llx\n", (unsigned long long)(g3 >> 64), (unsigned long long)g3, (long long)(h3 >> 40), (int)(w3 >> 128), w3 > 0, sizeof t3, (unsigned long long)E3); return 0; }
constexpr int a4[2] = { 1, 2 }; static_assert(a4[1] == 2); int b4[a4[1]]; enum { K4 = a4[0] };
int go4(void) { return sizeof b4 + K4; }
struct p5 { int x5; };
int go5(void) { struct p5 a5 = { 1 }; { struct p5 { int x5; } b5; b5 = a5; return b5.x5; } }
int go6(void) { return _Generic(int, int: 1, default: 2); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
}
