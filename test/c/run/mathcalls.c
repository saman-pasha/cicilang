#include <math.h>
#include <stdio.h>
int main(void) {
  double x = 2.75, y = -1.5; float z = 3.5f;
  printf("%g %g %g %g %g %g %g %g\n", floor(x), ceil(y), trunc(y), round(x), fabs(y), fmin(x, y), fmax(x, y), fma(x, y, x));
  printf("%g %g %g %g %ld %g %g\n", sqrt(x), pow(x, 2), exp(1.0), log(x), lround(x), fmod(7.5, 2.0), (double)sqrtf(z));
  printf("%g %g %g\n", __builtin_floor(x), __builtin_sqrt(4.0), copysign(3.0, y));
  return 0;
}
