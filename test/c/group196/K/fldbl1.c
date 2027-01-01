#include <float.h>
#include <stdio.h>
#include <string.h>
struct P { char c; long double d; }; union U { long double d; unsigned char b[sizeof(long double)]; };
__attribute__((noinline)) long double add(long double a, long double b) { return a + b * 2; }
__attribute__((noinline)) struct P make(long double x) { struct P p = { 'a', x }; return p; }
__attribute__((noinline)) int cmp(long double a, double b) { return a < b ? -1 : a > b; }
long double g = 1.5L, z; _Complex long double cz = 2.0L;
static void show(long double d) { union U u; memset(&u, 0, sizeof u); u.d = d; for (unsigned i = 0; i < sizeof u.b; i++) printf("%02x", u.b[i]); printf("\n"); }
int main(void) {
  printf("%d %d %d %d %d\n", (int)sizeof(long double), (int)_Alignof(long double), (int)sizeof(struct P), LDBL_MANT_DIG, LDBL_DIG);
  long double x = 0.1L, y = 3; show(x); show(add(x, y)); show(make(g).d); show(-x / y); show(LDBL_MAX); show(LDBL_MIN); show(__builtin_infl()); x++; show(x);
  printf("%d %d %d %d\n", cmp(x, 1), cmp(1, 1), cmp(0.5L, 1), (int)(x * 100)); double d = x; float f = y; printf("%g %g %ld\n", d, f, (long)(y * y));
  printf("%d\n", _Generic(x, double: 1, long double: 2)); long double a[2] = { 1, 2 }; show(a[1]); y = 12345678901234567LL; show(y); show(__real__ cz);
  return 0; }
