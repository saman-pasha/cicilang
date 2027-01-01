/* float128.c -- GNU's __float128 (1.6.96): globals, locals, arithmetic, comparisons, conversions to and from the integers, double,
   float and long double, a parameter and a result, a struct's member and an array's element, sizeof and _Alignof; the Q suffix,
   its text rounded once to the quad's format, the compound assignments and the steps, _Generic, and a quad's bits by memcpy */
#include <string.h>
#include <stdio.h>
__float128 g = 1.5;
__float128 h[2] = {0.25, -3.0};
struct Q { char c; __float128 v; } q = {'x', 2.0};
__float128 twice(__float128 x) { return x * 2; }
long double toldbl(__float128 x) { return (long double)x; }
int main(void) {
  __float128 a = g + h[0], b = a / 3, c = twice(a) - h[1];
  long long n = (long long)(c * 1000);
  int lt = a < c, eq = (a == (__float128)1.75), ne = b != a;
  double d = (double)b;
  float f = (float)a;
  __float128 i = 7, from_ld = (__float128)(long double)0.5, from_f = 0.125f;
  printf("%d %d %lld %d %d %d\n", (int)sizeof(__float128), (int)_Alignof(__float128), n, lt, eq, ne);
  printf("%.17g %.9g %.17g %.17g %.17g\n", d, (double)f, (double)(i / 2), (double)(from_ld + from_f), (double)toldbl(q.v));
  printf("%d %d %.3f\n", (int)(sizeof q), (int)((char *)&q.v - (char *)&q), (double)(-a));
  __float128 x = 2.5Q, y = 1.0q, t = 0.1Q, u = 0.1L, w = 0.1, big = 1.18973149535723176508575932662800702e4932Q, tiny = 0x1.8p-16400Q;
  unsigned long long bits[2];
  x += y; x *= 2; x -= 0.5; x /= 2; y++; --y;
  printf("%u %d %d %.3f\n", (unsigned)x, _Generic(x, __float128: 1, default: 0), (_Bool)y, (double)(x > y ? x : y));
  printf("%d %d %d %d %d\n", t == u, u == w, big > 1e308Q, tiny > 0, -t < 0);
  memcpy(bits, &t, 16);
  printf("%016llx %016llx\n", bits[1], bits[0]);
  memcpy(bits, &big, 16);
  printf("%016llx %016llx\n", bits[1], bits[0]);
  return 0;
}
