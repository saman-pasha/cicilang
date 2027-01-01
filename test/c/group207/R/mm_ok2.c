#include <stdio.h>
#include <stdlib.h>
struct S { int *p; int a[3]; };
static int f1(void) { int s = 0; { static int t[3] = {1, 2, 3}; int *p = t; s += p[1]; } { int *t = malloc(8); t[0] = 4; s += t[0]; free(t); } return s; }
static int f2(void) { int s = 0; { int t[3] = {1, 2, 3}; s += t[2]; } { int *t = malloc(8); t[0] = 4; int *q = t; s += q[0]; free(q); } return s; }
static int *f3(void) { { int t[2] = {1, 2}; if (t[0] == 2) return NULL; } int *t = malloc(4); if (t) *t = 6; return t; }
static int *f4(void) { { int t = 2; int *p = &t; if (*p == 1) return NULL; } static int t = 5; int *p = &t; return p; }
static int f5(void) { int s = 0; { struct S *v = malloc(sizeof *v); v->p = &s; s += v->p == &s; free(v); } { struct S v = {&s, {1, 2, 3}}; int *q = v.a; s += q[1] + *v.p; } { int v = 3; int *q = &v; s += *q; } return s; }
static int f6(int n) { int s = 0; for (int i = 0; i < n; i++) { char *b = malloc(4); b[0] = (char)i; s += b[0]; free(b); { char b[4] = {1, 2, 3, 4}; char *c = b + 1; s += *c; } } return s; }
static int f7(int *p) { { int *p = malloc(4); *p = 1; free(p); } *p = 3; return *p; }
static int f8(int n) { int r = 0; { FILE *f = stdout; r += f != NULL; } { int f = n; int *g = &f; *g += 1; r += f; } switch (n) { case 1: { int *q = malloc(4); *q = 2; r += *q; free(q); break; } default: { int q[2] = {1, 1}; int *z = q; r += z[1]; } } return r; }
int main(void) { int w = 0; int *a = f3(); printf("%d %d %d %d %d %d %d %d %d\n", f1(), f2(), a ? *a : 0, *f4(), f5(), f6(3), f7(&w), f8(1), f8(2)); free(a); return 0; }
