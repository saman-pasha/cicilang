#include <stdio.h>
/* a logical operator's constant is its left operand's where that decides it (C17 6.5.13, 6.6/3), and a block's array of a bound that folds takes its initializer */
static int calls;
static int g(int x) { calls++; return x; }
int k = 7;
enum { A = 1 || 1 / 0, B = 0 && 1 % 0, C = 1 ? 2 : 1 / 0, D = 1 || (3, 4) };
struct S { int b : 3 + (1 || 1 / 0); };
int f1[1 || 1 / 0], g1 = 0 && 1 / 0;
int main(void) {
  const int n = 3;
  int a[1 || g(3)] = { 5 };
  int c[1 ? 2 : k] = { 1 };
  int e[n] = { 1, 2 };
  int x = 1 || g(2), y = 0 && g(2), z = 1 && g(0), w = 0 || g(9);
  switch (k) { case 1 || 1 / 0: puts("one"); break; case 7: puts("seven"); }
  struct S s = { 7 };
  printf("%d %d %d %d %d %d\n", A, B, C, D, (int)sizeof f1 / (int)sizeof(int), g1);
  printf("%d %d %d %d %d %d\n", a[0], (int)(sizeof a / sizeof a[0]), c[1], (int)(sizeof c / sizeof c[0]), e[1] + e[2], (int)(sizeof e / sizeof e[0]));
  printf("%d %d %d %d %d %d\n", x, y, z, w, calls, s.b);
  return 0;
}
