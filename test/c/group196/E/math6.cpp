#include <cstdlib>
#include <cmath>
#include <cstdio>
namespace g { int abs(int x) { return x + 100; } }
struct S { int abs(int x) { return x + 200; } int f(int x) { return abs(x); } };
int main() { volatile int k = -7; std::printf("%d %ld %g %d %d %g %g\n", abs(k), std::labs(-5L), std::abs(-2.5), g::abs(k), S{}.f(k), std::fabs(-1.5), std::floor(2.5)); }
