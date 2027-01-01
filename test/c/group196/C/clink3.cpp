#include <cmath>
#include <cstdio>
#include <cstdlib>
struct V { double x, y; };
double fabs(V v) { return v.x + v.y; }
double abs(V v) { return v.x * v.y; }
V pow(V v, int n) { return V{v.x * n, v.y * n}; }
namespace g { double sqrt(V v) { return v.x; } double t(V v) { return sqrt(v) + ::sqrt(16.0) + std::sqrt(9.0f); } }
int main() { V v{2, 3}; printf("%g %g %g %g %d %g %g\n", fabs(v), fabs(-2.5), abs(v), std::abs(-1.5), abs(-7), pow(v, 3).x, pow(2.0, 3)); printf("%g\n", g::t(v)); }
