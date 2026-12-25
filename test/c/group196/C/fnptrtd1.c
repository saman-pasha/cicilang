// 1.6.214: a call through a pointer to a typedef's function type has its result's type
#include <stdio.h>
typedef int F(int); typedef double D(void); typedef F *FP; typedef struct { F *cb; D *d; } Ops; typedef const char *S(int);
static int f(int x) { return x * 2; } static double d(void) { return 1.5; } static const char *s(int k) { return k ? "yes" : "no"; }
#define T(e) _Generic((e), int: "int", double: "double", const char *: "text", default: "other")
int main(void) { F *g = f; D *h = d; FP q = f; Ops o = { f, d }; S *t = s; F *tab[2] = { f, f }; printf("%s %s %s %s %s %s %s %s\n", T(g(1)), T(h()), T(q(1)), T(o.cb(1)), T(o.d()), T(t(0)), T(tab[1](3)), T((*g)(1)));
  printf("%zu %zu %g %d\n", sizeof(h()), sizeof(g(1)), h() + g(1), g(1) - 1 - 1 - 1 - 1 - 1 - 1 - 1 - 1); __typeof__(h()) z = 0.25; printf("%g %s\n", z, t(1)); return 0; }
