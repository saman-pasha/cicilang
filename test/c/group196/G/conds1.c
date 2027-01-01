/* conditions as branches, the null pointer constant, const objects read as their values, the parts of a complex number (1.6.196) */
#include <stdio.h>
static int n;
static int t(int v) { n = n * 10 + v; return v; }
struct Z { double _Complex c; };
static const unsigned char UC = 200; static const _Bool BB = 5; const long BIG = 1L << 40; static volatile const int VC = 3;
enum E { A1 = 3 }; static const enum E EE = A1; static const char *const S = "abc";
static const struct { struct { int q[2]; short s; } in; unsigned u : 5; } KK = { { { 1, 2 }, -7 }, 9 };
#include <complex.h>
int main(void) {
  int r = 0; int *p = 0; int x = 5;
  if (!t(0)) r |= 1;
  if (!(t(1) && t(2))) r |= 2; else r |= 4;
  if (!t(0) || (t(3) && !t(0))) r |= 8;
  if ((t(0) || t(4)) && !(t(0) && t(5))) r |= 16;
  if (!!t(6)) r |= 32;
  if (!p && !(x == 6)) r |= 64;
  if (p || !x) r |= 128;
  if (1 && t(7)) r |= 256;
  if (0 || !t(8)) r |= 512; else r |= 1024;
  if (!(x > 4)) r |= 2048;
  while (!(t(1) && x < 7)) { x++; if (x > 9) break; }
  double _Complex z = 3.0 + 4.0 * I; float _Complex f = conjf(1.0f + 2.0f * I);
  printf("%d %d %d %g %g %g %g %g\n", r, n, x, creal(z), cimag(z), (double)cimagf(f), cimag(conj(z)), creal(2.5));
  printf("%d %d %ld %d %d %s %d %d\n", UC + 100, BB, BIG, VC, EE, S, KK.in.s, KK.in.q[1]);
  printf("%d %zu %d\n", KK.u, sizeof UC, *&UC);
  { const int UC = x; printf("%d\n", UC); }
  return !p ? (p == (void *)0) - 1 : 1;
}
