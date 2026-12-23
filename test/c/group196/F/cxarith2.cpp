extern "C" int printf(const char *, ...);
constexpr int g(unsigned v) { return v / 2; } constexpr int x7 = g(-2); constexpr int g2(unsigned v) { return v > 5; } constexpr int y = g2(-1); constexpr unsigned char q(unsigned char c) { return c >> 1; } constexpr int z = q(-1); constexpr long long k(unsigned v) { return v; } constexpr long long w = k(-1); constexpr long long r(unsigned v) { return v % 10; } constexpr long long rr = r(-3);
int main() { unsigned lv = -2; printf("%d %d %d %lld %lld %u\n", x7, y, z, w, rr, lv / 2); return 0; }
