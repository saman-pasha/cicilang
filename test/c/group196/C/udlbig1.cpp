// a raw literal operator's text of any size, a template's characters, beside a cooked one's
extern "C" int printf(const char *, ...);
constexpr int len(const char *s) { int n = 0; while (s[n]) ++n; return n; } constexpr int operator""_n(const char *s) { return len(s); } template <char... C> constexpr int operator""_c() { return sizeof...(C); } constexpr unsigned long long operator""_u(unsigned long long v) { return v / 2; }
static_assert(18446744073709551616_n == 20 && 0x1ffffffffffffffffffff_n == 23 && 1'000'000'000'000'000'000'000_n == 29 && 99999999999999999999999999_c == 26);
int main() { printf("%d %d %d %llu %llu\n", 340282366920938463463374607431768211456_n, 9223372036854775808_n, 12_c, 18446744073709551615_u, 9223372036854775808_u); }
