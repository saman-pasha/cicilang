#include <stdio.h>
int a[3] = {1, 2, 3}; struct S { int b[2]; } s = {{4, 5}};
int f(int *p) { return p[1]; }
int main(void) {
  int i = 0; int *p = (i++, a); int (*q)[3] = &a;
  printf("%d %d %d\n", (int)sizeof(i, a), f((i++, a)), (i++, a)[2]);
  printf("%d %d %d\n", *(i, a), (i, s.b)[1], (int)sizeof((i, s).b));
  printf("%d %d\n", p[1], (int)sizeof(i, *q));
  char *z = (i++, "abc"); printf("%s %d %d\n", z, (int)sizeof(i, "abc"), i);
  return 0;
}
