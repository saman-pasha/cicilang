#include <stdio.h>
#include <math.h>
#include <float.h>
static int xx = 3, yy = 4; extern int ex; int ex = 9;
double d1 = 1.5 > 1 ? 1 : 2.5; float f1 = 0 ? 1.5f : 2; long l1 = 1 ? 3 : 4L; int i1 = 1.25f == 1.25; int i2 = 0.1 + 0.2 == 0.3; int i3 = (1.5 > 1) + (2.5 < 1) * 4;
unsigned u1 = 1 ? -1 : 2u; long l2 = 1 ? -1 : 2u; char c1 = 1.0 ? 'a' : 'b'; int i4 = !0.0 + !1.0; int i5 = 0.0 || 0.0f; int i6 = -0.0 == 0.0; int i7 = 1.5L > 1.25L; int i8 = DBL_MAX > FLT_MAX;
struct s { const char *n; int v; int *p; }; struct s tab[] = { { 1.0 > 2 ? "no" : "yes", 1.5 < 2, 0.5 > 0 ? &xx : &yy }, { "k", 0 || 1.0, sizeof(int) > 2 ? 0 : &yy } };
int *q = &xx ? &yy : &xx; int arr[2] = { 5, 5 }; int big = 3 > 2 ? 1 ? 7 : 8 : 9; int m = 2.0 ? (0.0 ? 1 : 2) : 3; int neg = -(1.5 > 1); int bn = ~(2.5 > 3);
void *vp = 0 ? "a" : (void *)&ex; int (*fp)(const char *) = 1.5 > 2 ? 0 : puts; _Bool b1 = 1.5 > 2 || &ex; double inf = HUGE_VAL > 1 ? 1.5 : 0; int lg = 1 ? 1000000000000 > 5 : 0;
int main(void) { static int s1 = 2.5 >= 2.5; static double s2 = 1 ? 3 : 0.5;
 printf("%g %g %ld %d %d %d %u %ld %c %d %d %d %d %d\n", d1, f1, l1, i1, i2, i3, u1, l2, c1, i4, i5, i6, i7, i8);
 printf("%s %d %d %s %d %d\n", tab[0].n, tab[0].v, *tab[0].p, tab[1].n, tab[1].v, tab[1].p == 0);
 printf("%d %d %d %d %d %d %d %d %d %g %d %d %g\n", *q, arr[1], big, m, neg, bn, *(int *)vp, fp == puts, b1, inf, lg, s1, s2); return 0; }
