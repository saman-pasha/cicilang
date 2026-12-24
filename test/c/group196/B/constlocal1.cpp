// a block's const integer in a static local's initializer and in a conversion's words (1.6.196)
#include <cstdio>
struct S { static int next() { const int step = 2 + 3; static int n = step * 2; return n += step; } };
template <class T> T tf() { const T q = 4; static T s = q; return s++; }
int f() { const int k = 3; static int s = k; static const int t = k + 1; static double d = k; static int a[2] = {k, k * 2}; static long l = -k; return s + t + (int)d + a[1] + (int)l; }
int g(int n) { const int m = n; static int s = m; return s; }
int h(signed char); int w() { const int k = 300; signed char c = k; c = k + 1; return h(k) + c; }
int h(signed char c) { return c; }
int main() { w(); std::printf("%d %d %d %d %d %d\n", S::next(), S::next(), tf<int>(), tf<int>(), f(), g(7) + g(8)); return 0; }
