// a bit-field's width of a name with its scope (1.6.218)
#include <cstdio>
namespace n { constexpr int f(int x) { return x + 1; } constexpr int k = 3; struct T { static constexpr int g() { return 5; } enum { w = 6 }; }; }
struct Y { int bf : n::f(3); int dm; };
struct Z { unsigned a : n::k; unsigned b : n::T::g(); unsigned c : n::T::w; unsigned d : n::f(n::k) + 1; };
int main() { Y y; y.bf = 7; y.dm = 2; Z z; z.a = 7; z.b = 31; z.c = 63; z.d = 31; std::printf("%d %d %u %u %u %u %zu\n", y.bf, y.dm, z.a, z.b, z.c, z.d, sizeof(Z)); }
