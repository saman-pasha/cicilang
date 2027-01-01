#include <cstdio>
constexpr int operator""_n(const char *s) { int n = 0; while (s[n]) n++; return n; }
constexpr int operator""_s(const char *s, unsigned long n) { return (int)n + s[0]; }
constexpr long double operator""_v(long double v) { return v * 2; }
constexpr int operator""_v(unsigned long long v) { return (int)v; }
constexpr int operator""_c(char c) { return c; }
#define A 0x10_n + 020_n
#define P(x) x##_n
#define Q(x) P(x) + 0b1_n
#define STR "abc"_s
#define W(x) (x)
int main() {
  printf("%d %d %d %d\n", A, P(0x001), Q(0x10), STR);
  printf("%d %d %d\n", 0x10_n, W(0x100_n), 16_n);
  printf("%d %d\n", "x" "yz"_s, R"(a
b)"_s);
  printf("%Lg %d %Lg %d\n", 1.5_v, 5_v, 0x1p3_v, 'a'_c); int x = 3; int y = 1'000_n
    + 0xFF_n + (x ? 0x1_n : 01_n); printf("%d\n", y);
  auto f = [](int k) { return k + 0x7_n; }; printf("%d\n", f(0x3_n) + 0x0'0'3_n);
  return 0;
}
