/* 1.6.196: K&R parameters of narrow types arrive promoted, and a prototype's before them do not */
#include <stdio.h>
int r(x) char x; { return x; }
int r2(x, y) short x; unsigned char y; { return x + y; }
int f1(x) float x; { return (int)sizeof(x); }
int f2(x, k) float x; int k; { return x * x * 3.3f == 0.1f * 0.1f * 3.3f; }
float q(float);
float q(x) float x; { return x * 2; }
int c1(char, short);
int c1(a, b) char a; short b; { return a + b; }
int c2(int);
int c2(a) char a; { return a; }
double d1(double, float);
double d1(a, b) float a, b; { a += 1; return a + b + sizeof a; }
typedef float F;
F tf(x) F x; { return x / 3; }
float tq(F);
float tq(x) float x; { return x * 4; }
int arr(a, n) int a[]; int n; { return a[n]; }
int bb(x) _Bool x; { return x; }
static int add(a,
  b)
  char a;
  float b;
{ return a + b; }
float qq(int k,
  float);
float qq(k,
  x)
  int k;
  float x;
{ x += k; return x; }
static int s(c) unsigned char c; { return c; }
static int go(void) { return add(300, 1.5f) + (int)qq(2, 1.25f) + s(511); }
static int up(c) char c; { char *p = &c; *p += 1; return c; }
static int fp(f) float f; { return sizeof(f) + __builtin_types_compatible_p(__typeof__(f), float); }
static int shadow(c) char c; { { int c = 3; return c; } }
int main(void) {
  int v[3] = {1, 2, 3};
  printf("%d %d %d %d\n", r(300), r2(70000, 511), f1(1.0f), f2(0.1f, 2));
  printf("%g %d %d %g %g %d %d\n", q(1.5f), c1(300, 70000), c2(300), d1(0.1, 0.2f), tf(1.0f), arr(v, 1), bb(1));
  printf("%g\n", tq(1.25f));
  printf("%d %d %d %d\n", go(), up(300), fp(1.0f), shadow(2));
  return 0;
}
