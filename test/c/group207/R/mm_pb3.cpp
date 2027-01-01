#include <cstdio>
struct E { explicit operator bool() const { return true; } operator char() const { return 5; } }; struct F { explicit operator long() const { return 7; } operator int() const { return 8; } };
int main() { E e; F f; unsigned u(f); long l(f); long long k{f}; double d = static_cast<double>(f); printf("%d %d %u %ld %lld %g %d\n", e + (int)e, e ? 1 : 0, u, l, k, d, (int)(short)f); }
