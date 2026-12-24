/* functions of several versions (1.6.214; GCC's target and target_clones, clang's ifunc resolver) */
#include <stdio.h>
#include <string.h>
#include "mv1.h"
__attribute__((target("default"))) int f(void);
__attribute__((target("sse2"))) int f(void);
int before(void) { return f(); }
__attribute__((target("default"))) int f(void) { return 1; }
__attribute__((target("sse2"))) int f(void) { return 2; }
__attribute__((target("amx-tile"))) int nomv(void) { return 5; }
__attribute__((target("default"))) static const char *s(int a) { return a ? __func__ : 0; }
__attribute__((target("sse2,sse"))) static const char *s(int a) { static int n; n += a; return n > 1 ? "twice" : __func__; }
__attribute__((target("arch=knm"))) static const char *s(int a) { return a ? "knm" : "no"; }
__attribute__((target_clones("sse2", "sse", "default"))) int c(int a) { static int k = 3; k += a; return k + (int)strlen(__func__); }
__attribute__((target_clones("default,avx2"))) static double sum(const double *p, int n) { double r = 0; for (int i = 0; i < n; i++) r += p[i]; return r; }
extern int f_sse2(void) __asm__("f.sse2"); extern int f_if(void) __asm__("f.ifunc"); extern int c_1(int) __asm__("c.sse.1"); extern int c_d(int) __asm__("c.default.2");
int shadow(int f) { return f + 1; }
__attribute__((target("default"))) int hd(int a) { return a * 10; }
__attribute__((target("sse2"))) int hd(int a) { return a * 20; }
int main(void) {
  printf("%d %d\n", user(1), hd(2));
  double d[] = { 1, 2, 3, 4.5 };
  printf("%d %d %d\n", before(), f(), nomv());
  printf("%s ", s(1)); printf("%s\n", s(1));
  printf("%d ", c(1)); printf("%d\n", c(2));
  printf("%g %d\n", sum(d, 4), shadow(3));
  int (*p)(int) = c; printf("%d\n", p(0));
  printf("%d %d %d ", f_sse2(), f_if(), c_1(0)); printf("%d\n", c_d(0)); return 0; }
