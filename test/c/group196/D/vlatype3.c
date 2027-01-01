#include <stdio.h>
#include <stdlib.h>
int main(int c, char **v) {
  int n = c + 2; int a[n]; int buf[36]; for (int i = 0; i < 36; i++) buf[i] = i;
  printf("%d\n", (int)sizeof(__typeof__(a)));
  printf("%d\n", (int)sizeof(*(int (*)[n])buf));
  int (*p)[n] = (int (*)[n])buf;
  printf("%d %d\n", p[2][1], (*(p + 3))[0]);
  typedef int R[n]; R *q = (R *)buf; n = 1;
  printf("%d %d %d\n", q[2][1], (int)sizeof *q, (int)sizeof(R));
  printf("%d\n", ((int (*)[c + 3])buf)[2][1]);
  typedef struct { int k; } S; printf("%d\n", (int)sizeof(S[c + 1]));
  __typeof__(int[c + 4]) *w = (void *)buf; printf("%d\n", w[1][0]);
  return 0;
}
