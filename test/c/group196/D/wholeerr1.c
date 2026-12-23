/* an error of a warning's group leaves its expression whole: what stands around it has its own words, and nothing is said twice (1.6.196) */
#include <stdlib.h>
#include <string.h>
int f(int *p);
struct P { int x, y; int *q; };
int one(int *p, char *s) {
  strlen(5);
  int a[2] = { "a", 2, 3, 4 };
  struct P g = { "x", 1, 0, 2 };
  int q = f(1) + zz;
  int *r = 5; int *t = 6;
  int *u = 7, *v = 8;
  f("x") + 1;
  return *r + *t + *u + *v + q + a[0] + g.y;
}
int main(void) { return 0; }
