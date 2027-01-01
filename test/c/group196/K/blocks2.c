#include <stdio.h>
void *_NSConcreteStackBlock[32]; void *_NSConcreteGlobalBlock[32];
void _Block_object_assign(void *d, const void *s, const int f) { *(const void **)d = s; (void)f; }
void _Block_object_dispose(const void *p, int f) { printf("dispose %d\n", f); (void)p; }
struct Desc { unsigned long reserved, size; const char *sig; };
struct Lit { void *isa; int flags, reserved; void *fn; struct Desc *d; };
static void show(const void *b) { const struct Lit *l = b; printf("%s %x %lu %s\n", l->isa == (void *)_NSConcreteStackBlock ? "stack" : "global", (unsigned)l->flags, l->d->size, l->d->sig); }
typedef int (^BT)(int);
struct P { int x, y; double d; }; union U { int i; float f; };
static int apply(int (^b)(int), int v) { return b(v); }
static int twice(BT b, int v) { return b(b(v)); }
int (^gb)(int, int) = ^(int a, int b) { return a * b; };
int main(void) {
  int k = 3; const char *s = "str"; struct P p = {1, 2, 3.5};
  int (^b)(int) = ^(int x) { return x + k; };
  printf("%d\n", b(1)); show(b); k = 100; printf("%d\n", b(1));
  printf("%d %d\n", apply(^(int x) { return x * k; }, 4), twice(b, 10));
  void (^v)(void) = ^{ printf("hello %s %d %g\n", s, p.y, p.d); }; v(); show(v);
  double (^d)(double, char, struct P, struct P *, char *, const char *, int *, unsigned long) = ^double(double q, char c, struct P pp, struct P *ppp, char *cs, const char *ccs, int *ip, unsigned long ul) { return q + c + pp.x + ppp->y + (cs == 0) + (ccs == 0) + *ip + ul; }; int z = 5;
  printf("%g\n", d(1.5, 2, p, &p, 0, 0, &z, 7)); show(d); show(gb); printf("%d\n", gb(6, 7));
  __block int cnt = 10; void (^inc)(void) = ^{ cnt++; cnt += k; }; inc(); inc(); printf("%d\n", cnt); cnt = 1; inc(); printf("%d\n", cnt); 
  int (^nest)(int) = ^(int a) { int m = a + k; int (^in)(int) = ^(int c) { return c + m + a + k + z; }; return in(1); }; printf("%d\n", nest(2)); show(nest);
  static int st = 4; int (^sb)(void) = ^{ st++; return st; }; sb(); printf("%d %d\n", sb(), st); show(sb);
  struct P (^sp)(int) = ^(int i) { struct P r = {i, i + 1, 0.5}; return r; }; printf("%d %d\n", sp(3).x, sp(3).y); show(sp);
  BT arr[2] = { ^(int x) { return x + 1; }, ^(int x) { return x + k; } }; printf("%d %d\n", arr[0](1), arr[1](1)); show(arr[1]);
  if (b && v) printf("%d\n", (k ? b : arr[0])(5)); { int k = 7; int (^h)(void) = ^{ return k; }; printf("%d\n", h()); } for (int i = 0; i < 2; i++) { int (^l)(void) = ^{ return i; }; printf("%d", l()); }
  union U u = {3}; enum E { EA, EB } e = EB; int (^ue)(union U, enum E, _Bool, short, float, long double, int (*)(int)) = ^(union U a, enum E f, _Bool g, short h, float i, long double j, int (*fp)(int)) { return a.i + (int)f + g + h + (int)i + (int)j + (fp != 0) + (int)e + u.i; }; printf("%d\n", ue(u, e, 1, 2, 3, 4, 0)); show(ue);
  return 0; }
