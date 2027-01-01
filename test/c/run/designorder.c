/* C17 6.7.9 as clang builds it: designated items evaluated in their places' order, a character array's own list, a global
   record's items converted, and a label that a later reached goto names (1.6.116) */
#include <stdio.h>
struct S { int a, b, c; };
struct P { signed char a; short b; };
struct Q { struct P p; unsigned char u; signed char arr[2]; };
struct Q g4 = { 1, 2, 30 };
static int f(int x) { printf("f%d ", x); return x; }
static int hop(int x) {
  if (x > 5) goto later;
  return 0;
again:
  x = x * 2;
  return x;
later:
  if (x > 9) goto again;
  return 1;
}
int main(void) {
  struct S s = { .c = f(3), .a = f(1), .b = f(2) };
  int arr[3] = { [2] = f(6), [0] = f(4), [1] = f(5) };
  struct S t = { .b = f(8), f(9), .a = f(7) };
  signed char ca[3] = { 100, -100, 50 };
  struct Q q = { .u = 7, .p = { 3, 4 } };
  printf("| %d %d %d %d %d %d %d %d %d\n", s.a, s.b, s.c, arr[0], arr[1], arr[2], t.a, t.b, t.c);
  printf("%d %d %d %d %d %d %d %d\n", ca[0], ca[1], ca[2], q.p.a, q.p.b, q.u, g4.p.a, g4.u);
  printf("%d %d %d\n", hop(3), hop(7), hop(12));
  return 0;
}
