#include <cstdio>
static int x = 4, y = 5;
static const char *const a = 2 == 2 ? "two" : "other";
static int *p = 1 ? &x : &y;
int k = 1.5 > 1, m = !0.0, n = 1.5 > 1 && 2.5 > 2;
double d = 1.5 > 2 ? 1 : 2.5;
bool b = 1.5 != 1.5;
int main() { static const char *s = sizeof(int) == 4 ? "in" : "out"; std::printf("%s %d %d %d %d %g %d %s\n", a, *p, k, m, n, d, b, s); return 0; }
