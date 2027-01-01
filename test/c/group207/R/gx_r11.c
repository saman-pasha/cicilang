#include <stdio.h>
#include <string.h>
struct P { int a, b; }; struct Q { struct P p; int k[3]; const char *s; };
enum { A = (int){1}, B = *&(int){2}, C = (struct P){3, 4}.b };
static int a = *&(int){1}; int b = (int){3}; int f = *&*&(int){2}; double g = *&(double){1.5}; float gf = (float){2};
int y6 = (struct P){1, 2}.a; int y7 = (&(struct P){1, 2})->b; int y8 = (*&(struct P){1, 2}).b; int w = *(int *)&(int){9};
int y9 = (struct { int a[2]; }){{1, 2}}.a[1]; struct P pr = *&(struct P){1, 2}; struct P ps[2] = { (struct P){1, 2}, *&(struct P){3, 4} };
struct Q qq = { *&(struct P){1, 2}, { (struct P){5, 6}.b, [2] = (const int[]){7, 8, 9}[2] }, *&(const char *){"ab"} };
static int y; int *r = *&(int *){&y}; char c = (const char[]){"ab"}[1]; int e = *(const int[]){4}; int arr[(int){3}];
struct S { int b : (int){3}; } bs = { 2 }; long l = (long){1} << 40; unsigned char u = (unsigned char){200};
int sw(int k) { switch (k) { case (int){1}: return 10; case *&(int){2}: return 20; } return 0; }
_Static_assert((int){1}, "");
int main(void) { static int sa = (int){1}; static struct P sp = *&(struct P){11, 12};
  printf("%d %d %d %d %d %d %g %g\n", A, B, C, a, b, f, g, gf); printf("%d %d %d %d %d %d %d\n", y6, y7, y8, w, y9, pr.a, pr.b); printf("%d %d %d %d\n", ps[0].a, ps[0].b, ps[1].a, ps[1].b);
  printf("%d %d %d %d %d %s\n", qq.p.a, qq.p.b, qq.k[0], qq.k[1], qq.k[2], qq.s); printf("%d %c %d %d %d %ld %d\n", r == &y, c, e, (int)(sizeof arr / sizeof arr[0]), bs.b, l, u);
  printf("%d %d %d %d %d\n", sw(1), sw(2), sw(3), sa, sp.b); return 0; }
