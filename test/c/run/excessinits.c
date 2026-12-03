/* C'S EXCESS ITEMS OF AN INITIALIZER, CLANG'S WARNINGS (1.6.104; C17 6.7.9/2): an element past an array's bound, a member past a
   struct's last, a union's second item, a scalar's second value and a literal longer than its array build, each object holding
   what clang's holds -- the items before the excess one, the bound's characters -- and the items from the excess one on are
   dropped: a call among them never runs, a designator after them places nothing. Each was refused, `excess elements in array
   initializer', as C++ still refuses it */
#include <stdio.h>
static int calls;
static int f(int x) { calls++; return x * 2; }
struct pt { int x, y; };
union num { int i; char c; };
int ga[2] = {1, 2, 3};
struct pt gp = {4, 5, 6};
union num gu = {7, 8};
static char gs[3] = "hello";
int gd[2] = {1, 2, 3, [0] = 9};
struct pt gq = {1, 2, 3, .x = 7};
int main(void) {
  int la[2] = {10, 20, 30, [0] = 90};
  struct pt lp = {11, 12, f(13)};
  int lv = {14, f(15)};
  char ls[2] = "xyz";
  int *cl = (int[2]){16, 17, f(18)};
  static int st[1] = {19, 20};
  struct { int a[2]; int b; } nest = {{21, 22, 23}, 24};
  union num lu = {25, 26};
  printf("%d %d %zu %d %d %d %d %c%c%c\n", ga[0], ga[1], sizeof ga, gp.x, gp.y, gu.i, (int)sizeof gs, gs[0], gs[1], gs[2]);
  printf("%d %d %d %d\n", gd[0], gd[1], gq.x, gq.y);
  printf("%d %d %d %d %d %c%c\n", la[0], la[1], lp.x, lp.y, lv, ls[0], ls[1]);
  printf("%d %d %d %d %d %d %d\n", cl[0], cl[1], st[0], nest.a[0], nest.a[1], nest.b, lu.i);
  printf("%d\n", calls);
  return 0;
}
