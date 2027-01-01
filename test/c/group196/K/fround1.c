#include <fenv.h>
#include <stdio.h>
volatile double one = 1.0, three = 3.0; volatile float f1 = 1.1f; volatile int big = 16777217; volatile long bigger = 9007199254740993L;
__attribute__((noinline)) double third(void) { return 1.0 / 3.0; }
__attribute__((noinline)) double q(double a, double b) { return a / b; }
__attribute__((noinline)) int less(double a, double b) { return a < b; }
int main(void) {
  int m[4] = { FE_TONEAREST, FE_UPWARD, FE_DOWNWARD, FE_TOWARDZERO };
  for (int i = 0; i < 4; i++) {
    fesetround(m[i]); double t = third(), u = q(one, three), v = q(-one, three); float w = (float)(one / three), x = (float)big; double y = (double)bigger, s = one + 1e-20, z = f1 * f1; long double l = 1.0L / 3.0L; int lt = less(one, three); double c = 0.1 + 0.2;
    fesetround(FE_TONEAREST); printf("%a %a %a %a %a %a %a %a %La %d %a %d\n", t, u, v, w, x, y, s, z, l, lt, c, (int)(three / 2)); }
  return 0; }
