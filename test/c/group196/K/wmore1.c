#include <stdio.h>
#include <string.h>
#include "wmore1.h"
int glob; enum E { E1, E2, E3 }; typedef int T1; extern int other(int glob);
int np(int a) { return a; }
static int sp(void); int emp();
int fall(int a, enum E e) {
  int n = 0;
  switch (a) {
  case 1: n++;
  case 2: n = 2; break;
  case 3: case 4: n = 3;
    __attribute__((fallthrough));
  case 5: { n++; if (n) break; }
  case 6: { n++; break; }
  case 7: if (n) return 1; else return 2;
  case 8: n++; /* fallthrough */
  default: n++; }
  switch (e) { case E1: n++; break; default: break; }
  switch (a) { case 1: break; }
  switch (a) { case 9: n++; }
  for (int i = 0; i < 3; i++) switch (i) { case 0: continue; case 1: n++; case 2: ; }
  return n; }
int shadow(int a, int b) { int glob = 1; { int a = 2; glob += a; } for (int b = 0; b < 2; b++) { int b = 3; glob += b; } { int fall = 2; glob += fall; } { int E1 = 0, T1 = 1; glob += E1 + T1; } extern int ext; { int ext = 1; glob += ext; } static int st; { int st = 1; glob += st; } return glob + a + b + st; }
int vla(int n) { int a[n];
  a[0] = 1; n++; int late = a[0]; return late; }
float dbl(float f, double d) { float g = f * 2.0; if (d == 1.0) g = f + d; if (f == g) g = 1; d = f; printf("%f", f); return g; }
void *pa(void *p, int (*q)(int)) { p++; (void)(q + 1); return p + 1; }
const char *cq(const char *p, char *b) { char *q = (char *)p; int *ip = (int *)b; *ip = 1; (void)q; return p; }
int conv(long l, unsigned u, double d, int i, char c) { int a = l; char x = i; unsigned v = i; float f = d; int z = d; short s = l; c += i; u = -i; i = u; unsigned long ul = i; size_t sz = strlen("a") + i; return a + x + v + f + z + s + c + u + i + ul + sz; }
#define UNUSEDM 1
void fmt(const char *f) { printf(f, 1); }
int comma(int a) { return (a++, a); }
int main(void) { return 0; }
