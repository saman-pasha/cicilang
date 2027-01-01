#include <cstdio>
int g(int k) { return k + 1; } struct U { static long pw(long a, long b) { long r = 1; while (b-- > 0) r *= a; return r; } };
struct T { static constexpr long size(unsigned char t); static const unsigned char Z = 7; int k = 3; constexpr int f() const { return g(k); } constexpr int h(const int &r) const { return k > 5 ? 1 : g(r) + k; } };
constexpr long T::size(unsigned char t) { return U::pw(2, (t & T::Z) - 1); } constexpr int one(int t) { return t ? 1 : g(t); }
static_assert(one(3) == 1, ""); int main() { T t; printf("%ld %d %d %d\n", T::size(0x1c), t.f(), t.h(4), one(0)); }
