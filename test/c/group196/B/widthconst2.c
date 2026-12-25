#include <stdio.h>
#include <limits.h>
#include <stddef.h>
/* the widths, the enumerators and the bounds that are constants, a block's const object's among them */
enum { K = 5 }; const int fc = 3; struct Q { char c; int i; };
struct A { int a : sizeof(int) * CHAR_BIT; int b : __builtin_popcount(7); int c : (char)300 & 7; int d : K; int e : fc; unsigned f : offsetof(struct Q, i); int g : 'a' - 90; int h : 1 ? 2 : 1 / 0; int i : _Alignof(long); int j : (int)2.5; int k : K > 3; int l : sizeof(struct Q[2]); };
int main(void) {
  const int n = 3; const long m = n + 1; const double d = 2.5; static const int s = 6; register const short r = 2;
  struct B { int a : n; int b : m * 2; int x[n + 1]; unsigned c : (int)d; } b = { 1, 100, { 1, 2, 3, 4 }, 3 };
  enum { X = n, Y, Z = s * 2, W = r };
  int e[n] = { 1, 2 }, e2[m][r] = { { 1 }, { 2, 3 } }; char t[n + 1] = "abc"; int des[] = { [n] = 4, 5 };
  static int lh[2] = { n, n + 1 };
  static const int *ps = &s; static int zn = sizeof(r) + 1;
  static int st[n], sv = n * 2; static double sd = n * d; int *lit = (int[n]){ 7, 8 };
  _Static_assert(n == 3 && sizeof(struct B) == 24, "n");
  { int n = 9; enum { P = 1 }; int v[n]; v[0] = n; printf("%d %d\n", v[0], (int)sizeof v); }
  switch (sv) { case n: puts("three"); break; case n * 2: puts("six"); break; case m ... n + 2: puts("range"); }
  struct A a = { .a = -1, .b = 3, .d = 15, .e = 3, .l = 1 };
  printf("%d %d %d %d\n", *ps, zn, lh[0], lh[1]); printf("%d %d %d %d %d\n", X, Y, Z, W, (int)sizeof b);
  printf("%d %d %d %d %d %d %d\n", b.a, b.b, b.x[3], (int)b.c, e[1] + e[2], e2[1][1], (int)(sizeof e2 / sizeof(int)));
  printf("%s %d %d %d %g %d %d %d\n", t, des[3] + des[4], (int)(sizeof st / sizeof st[0]), sv, sd, lit[1], lit[2], (int)sizeof((int[n]){ 1 }));
  printf("%d %d %d %d %d\n", a.a, a.b, a.d, a.e, a.l);
  return 0;
}
