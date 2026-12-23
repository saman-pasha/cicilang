#include <stdio.h>
#include <stdarg.h>
typedef double _Complex dc; typedef float _Complex fc; typedef int _Complex ic; typedef long double _Complex lc; typedef unsigned char _Complex cc;
static void P(dc z) { printf("%g %g|", __real__ z, __imag__ z); }
#define N puts("")
struct S { fc z; int k; dc w[2]; } gs = { { 1, 2 }, 3, { 4, { 5, 6 } } }, gt = { 1, 2, { 3, 4 } };
fc gq = { 3, 4 }; ic gi = { 3, 4 }; lc gl = { 1.5L, 2.5L }; dc ge = {}, go = { 7 }; fc ga[3] = { { 1, 2 }, 3, 4 }; dc gz = -0.0; 
dc fr(int a) { return a; } fc ff(double a) { return a; } double fd(dc z) { return z; } dc fg(fc z) { return z; } ic fi(short a) { return a; } lc fl(ic z) { return z; } dc fcast(int *p) { return *p; }
dc id(dc z) { return z; } fc idf(fc z) { return z; }
_Bool bb(dc z) { return z; }
fc va(int n, ...) { va_list ap; va_start(ap, n); fc r = va_arg(ap, fc); double d = va_arg(ap, double); fc s = va_arg(ap, fc); int k = va_arg(ap, int); dc t = va_arg(ap, dc); va_end(ap); P(r); P(s); P(t); printf("%g %d|", d, k); return r + s; }
int side; dc *place(dc *p) { side++; return p; }
int main(void) {
  double _Complex z = 1 + 2i, w = { 3, -1 }; float _Complex f = { 1.5f, 2 }; int k = 3; long l = 4; double d = 0.5; ic i = { 7, 5 }; cc c = { 200, 100 }; long double _Complex L = { 1, 2 };
  z += 2.0; P(z); z += w; P(z); z *= l; P(z); z -= f; P(z); z /= k; P(z); z *= w; P(z); z /= w; P(z); f *= d; P(f); f += z; P(f); i += k; P(i); i *= i; P(i); i /= k; P(i); i -= 2.7; P(i); c += c; P(c); L += z; P(L); L *= 2; P(L); N;
  d += z; k += z; printf("%g %d\n", d, k); d = 0.5; k = 3;
  z++; P(z); --z; P(z); P(z++); P(z); P(--z); P(~z); P(-z); P(+z); i++; P(i); P(~i); i--; P(i); f--; P(f); P(~f); N;
  *place(&z) += 1; (*place(&z))++; P(z); printf("%d\n", side);
  P(gs.z); P(gs.w[0]); P(gs.w[1]); printf("%d %d %g|", gs.k, gt.k, (double)__real__ gt.w[1]); P(gt.z); P(gq); P(gi); P(gl); P(ge); P(go); P(ga[0]); P(ga[1]); P(ga[2]); P(gz); N;
  P(fr(5)); P(ff(5.5)); printf("%g|", fd(z)); P(fg(f)); P(fi(9)); P(fl(i)); P(fcast(&k)); P(id(k)); P(id(f)); P(idf(w)); P(idf('a')); N;
  dc zero = 0, im = 2i; if (im) puts("im"); if (!zero) puts("zero"); while (zero) puts("no"); for (; !im;) { } printf("%d %d %d %d\n", im && 1, zero || 0, im == 2i, im != zero); printf("%d %d\n", (_Bool)im, bb(im) + bb(zero));
  printf("%d|", (int)sizeof(k > 2 ? 1.0 : z)); P(k > 2 ? 1.0 : z); P(k < 2 ? 1.0 : z); P(k > 2 ? z : 1); P(k < 2 ? z : 1.5f); P(k < 2 ? 2 : f); P(k < 2 ? i : z); N;
  struct S s = { { 1, 2 }, 3, { 4, { 5, 6 } } }; P(s.z); P(s.w[0]); P(s.w[1]); static fc st = { 9, 8 }; P(st); P((fc){ 5, 6 }); dc arr[] = { { k, k + 1 }, k, d }; P(arr[0]); P(arr[1]); P(arr[2]); N;
  P(va(5, f, 2.5, (fc){ 1, 2 }, 42, z)); N;
  dc nz = { 1, -0.0 }; nz = nz + 1.0; P(nz); nz = 1.0 - (dc){ 1, 0 }; P(nz); nz = 2.0 * (dc){ 1.0 / 0.0, 0 }; P(nz); nz = (dc){ 1.0 / 0.0, 3 } / 2; P(nz); nz = 1 / (dc){ 0, 0 }; P(nz); N;
  switch (k) { case 3: if (z == z && z != w) puts("sw"); }
  return 0; }
