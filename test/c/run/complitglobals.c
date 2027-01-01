/* complitglobals.c -- compound literals at file scope (1.6.94; C17 6.5.2.5/5): a struct's address, an array's that decays,
   an array's address, one inside a struct's initializer and an array's of pointers, each its own object of static storage */
#include <stdio.h>
struct P { int a, b; };
struct H { struct P *p; const char *name; };
struct P *q = &(struct P){1, 2};
int *ip = (int[]){3, 4, 5};
int (*pa)[2] = &(int[2]){6, 7};
struct H h = { &(struct P){8, 9}, "h" };
const char **names = (const char *[]){"one", "two"};
struct P *r = &(struct P){.b = 10};
double *dp = (double[]){1.5, 2.5};
int main(void) {
  q->a += 10;
  printf("%d %d %d %d %d %d %d\n", q->a, q->b, ip[0], ip[2], (*pa)[1], h.p->a + h.p->b, r->a + r->b);
  printf("%s %s %s %.1f\n", h.name, names[0], names[1], dp[0] + dp[1]);
  printf("%d\n", q != h.p && (void *)ip != (void *)pa);
  return 0;
}
