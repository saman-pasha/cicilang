// what the statement rules of 1.6.76 keep in C: a case value in two switches and in a nested one, a character's and an
// enumerators' sum as case values, a break and a continue in a switch in a loop, a goto of a later label, names declared
// again in inner and sibling blocks and in a for's body, extern, typedef and a function declared twice in a block, arrays
// whose bounds are constant expressions, members through a typedef and a pointer, a record with an array member assigned
// whole, a void function's return of a void call
#include <stdio.h>
enum E { A, B, C };
typedef struct { int v[2]; int n; } R;
static void nothing(void) { }
static void calls(void) { return nothing(); }
static int sw(int x, int y) {
  int r = 0;
  switch (x) {
  case 1: r += 1;
    switch (y) { case 1: r += 10; break; case 2: r += 20; break; }
    break;
  case 2: r += 2; break;
  case 'a': r += 97; break;
  case B + C: r += 3; break;
  }
  switch (y) { case 1: r += 100; break; default: break; }
  return r;
}
static int loops(void) {
  int s = 0;
  for (int i = 0; i < 6; i++) {
    switch (i) { case 1: continue; case 4: break; default: s += i; }
    if (i == 5) break;
  }
  return s;
}
static int jumps(int x) {
  if (x) goto done;
  x = 7;
done:
  return x;
}
static int scopes(void) {
  int a = 1;
  { int a = 2; { int a = 3; (void)a; } a++; (void)a; }
  { int b = 4; a += b; }
  { int b = 5; a += b; }
  for (int i = 0; i < 1; i++) { int i = 9; a += i; }
  extern int ext; extern int ext;
  typedef int T; typedef int T;
  T t = 1;
  int f(void); int f(void);
  return a + t + ext;
}
int ext = 0;
static char ok[(1 > 0) ? 1 : -1];
static int bound[2 * 2 - 1];
int main(void) {
  R r = { { 1, 2 }, 2 }, q;
  R *p = &r;
  q = r;
  q.v[1] = 5;
  calls();
  printf("%d %d %d %d\n", sw(1, 1), sw(2, 2), sw('a', 0), sw(3, 1));
  printf("%d %d %d %d\n", loops(), jumps(1), jumps(0), scopes());
  printf("%d %d %d %d %d\n", (int)sizeof ok, (int)(sizeof bound / sizeof bound[0]), p->v[0], q.v[1], p->n);
  return 0;
}
