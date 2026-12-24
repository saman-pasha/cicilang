#include <errno.h>
#include <math.h>
#include <stdio.h>
#ifdef __FAST_MATH__
#define F "fast "
#else
#define F "plain "
#endif
#ifdef __NO_MATH_ERRNO__
#define E "noerrno"
#else
#define E "errno"
#endif
volatile double a = 1.0 + 0x1p-52, b = 1.0 - 0x1p-53, c = -1.0, d = 3.0, z = 0.0; volatile float x = 1.1f, y = 1.3f, w = -1.43f; volatile long double la = 1.0L + 0x1p-60L, lc = -1.0L;
__attribute__((noinline)) double f1(double a, double b, double c) { return a * b + c; }
__attribute__((noinline)) double f2(double a, double b, double c) { return c + a * b; }
__attribute__((noinline)) double f3(double a, double b, double c) { return a * b - c; }
__attribute__((noinline)) double f4(double a, double b, double c) { return c - a * b; }
__attribute__((noinline)) double f5(double a, double b, double c) { double t = a * b; return t + c; }
__attribute__((noinline)) double f6(double a, double b, double c) { double t = c; t += a * b; t -= b * c; return t; }
__attribute__((noinline)) double f7(double a, double b, double c) { double t; return (t = a * b) + c; }
__attribute__((noinline)) double f8(double a, double b, double c, double d) { return a * b + c * d; }
__attribute__((noinline)) float g1(float a, float b, float c) { return a * b + c; }
__attribute__((noinline)) double g2(float a, float b, double c) { return a * b + c; }
__attribute__((noinline)) long double l1(long double a, long double b, long double c) { return a * b + c; }
__attribute__((noinline)) double t1(double a, double b, double c) { return a > 0 ? a * b + c : a * b - c * a; }
int main(void) {
  printf(F E " %d\n", __FINITE_MATH_ONLY__);
  printf("%a %a %a %a %a\n", f1(a, b, c), f2(a, b, c), f3(a, b, -c), f4(a, b, c), f5(a, b, c));
  printf("%a %a %a\n", f6(a, b, c), f7(a, b, c), f8(a, b, c, a));
  printf("%a %a %La %a\n", g1(x, y, w), g2(x, y, w), l1(la, la, lc), t1(a, b, c));
  errno = 0; volatile double r = sqrt(-d); printf("%d\n", errno);
  return 0; }
